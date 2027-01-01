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
	m_block9: column(9), m_block10: column(10), m_block6: column(6), m_block7: column(7), m_block8: column(8), m_block2: column(2), m_block3: column(3), m_block4: column(4), m_block5: column(5),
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
const bay = (w, foot = 16, faces = [3], top = 37) => piece(k => {
	const x0 = -8, x1 = w * 16 - 8, mid = (x0 + x1) / 2, r = (x1 - x0) / 2 - 4, cy = top - 2 - r;
	for (const z of faces) {
	for (const x of [x0, x1 - 4]) { k.B('stone', x, foot, z, 4, top - foot, 5); k.B('stone', x - 1, foot, z - 1, 6, 3, 7); k.B('stone', x - 1, cy - 2, z - 1, 6, 2, 7); }
	const len = Math.round(2 * r * Math.tan(Math.PI / 16)) + 1;
	for (let a = 0; a <= 180; a += 22.5) {
		const t = a * Math.PI / 180, end = a === 0 || a === 180;
		k.C('stone', mid - r * Math.cos(t), cy + r * Math.sin(t) - 2 + (end ? len / 4 : 0), z + 3, end ? Math.ceil(len / 2) : len, 3, 5 + ((a / 22.5) % 2), [0, 0, 90 - a]);
	}
	for (let x = x0 + 4; x < x1 - 4; x += 4) { const dx = Math.min(Math.abs(x - mid), Math.abs(x + 4 - mid)), y = cy + Math.round(Math.sqrt(Math.max(0, r * r - dx * dx))); if (top > y) k.B('stone', x, y, z + 1, 4, top - y, 3); }
	k.B('stone', x0, top - 2, z, x1 - x0, 2, 6);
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

// the taller masses, built at their real size (the engine never scales them: texels and tiles stay true)
const grow = (cubes, sx, sy) => cubes.map(([m, f, t, r]) => [m, [Math.round(f[0] * sx), Math.round(f[1] * sy), f[2]], [Math.round(t[0] * sx), Math.round(t[1] * sy), t[2]], r]);
Object.assign(PIECES, {
	m_gable_great: grow(PIECES.m_gable, 1.6, 1.5),            // 5 tiles wide
	m_window_great: grow(PIECES.m_window_tall, 1, 1.5), m_pier_great: grow(PIECES.m_pier, 1, 1.5),
	// the heart's arch, 5 tiles, the same both sides: a leg filling one tile each end, three tiles to walk through, a round
	// head stepped in whole blocks (no turned cubes). The legs reach a level below zero, onto the dais step they stand on.
	m_heart_arch: piece(k => {
		for (const x of [-32, 32]) { k.C('stone', x, -8, 0, 16, 80, 12); k.C('stone', x, -8, 0, 16, 5, 16); k.C('stone', x, 38, 0, 16, 4, 14); }
		for (let x = -24; x < 24; x += 4) {
			const y = 40 + Math.round(Math.sqrt(576 - (x + 2) * (x + 2)));   // the head: radius 24 over the springing at 40
			k.B('stone', x, y, -6, 4, 72 - y, 12); k.B('stone', x, y, -7, 4, 4, 14);   // the wall over it, and the ring proud of it
		}
		k.B('stone', -40, 72, -7, 80, 4, 14);
		for (const x of [-34, 34]) k.C('stone', x, 76, 0, 12, 10, 10);
		k.C('stone', 0, 76, 0, 12, 5, 10);
	}),
});

// the west tower is the east one in a mirror; the low arches carry the walkway at level 4
const mirror = cubes => cubes.map(([m, f, t, r]) => [m, [-t[0], f[1], f[2]], [-f[0], t[1], t[2]], r && [r[0], -r[1], -r[2]]]);
Object.assign(PIECES, {
	m_keeptower_w: mirror(PIECES.m_keeptower),
	m_vialow1: bay(1, 0, [3, -8], 21), m_vialow2: bay(2, 0, [3, -8], 21),
});

const rail = x => piece(k => {
	k.B('stone', x, 29, -8, 3, 3, 16);
	k.B('stone', x, 32, -8, 3, 2, 16); for (const z of [-3, 1, 5]) k.B('stone', x + 0.5, 34, z, 2, 6, 2); k.B('stone', x, 40, -8, 3, 2, 16);
	k.B('stone', x - 0.5, 32, -8, 4, 12, 4); k.B('stone', x - 1, 44, -8.5, 5, 2, 5);
});
// the river crossing: a high bridge walked at level 5 (y = 32), legs down into the water; zero is the ground of level 1
Object.assign(PIECES, {
	r_deck: piece(k => { k.B('stone', -8, 29, -8, 16, 3, 16); }),
	r_arch: bay(2, -16, [3, -8], 29),
	// the bridge's railing, one tile, standing just outside the deck so the whole tile stays free: a corbelled ledge, a kerb,
	// three balusters under a handrail, and a capped post where tiles meet
	r_edge_w: rail(-11), r_edge_e: rail(8),
	// the bandits' barricade, two tiles long (anchor: the west one): a plank wall a head taller than a man, propped from behind
	r_barricade: piece(k => {
		[23, 26, 24, 22, 25, 27, 24, 21, 26, 23].forEach((h, i) => k.B('plank', -8 + i * 3, 32, 3, i === 9 ? 5 : 3, h, 2));
		for (const y of [36, 51]) k.B('bark', -9, y, 5, 34, 2, 1);
		for (const x of [-6, 7, 20]) k.C('bark', x + 1, 32, -2, 2, 18, 2, [30, 0, 0]);
	}),
	// the bandits' plank over the broken span, with the stumps of the old deck at either end
	r_plank: piece(k => {
		for (const x of [-6, 0]) k.B('plank', x, 30, -9, 6, 2, 18);
		for (const z of [-6, 4]) k.B('bark', -7, 28, z, 14, 2, 2);
		k.B('stone', -8, 29, -8, 2, 3, 4); k.B('stone', 6, 29, 4, 2, 3, 4);
	}),
	// piers standing out of the water beside the bridge, ending as bays of its parapet; the end ones are the stouter
	r_pier: piece(k => {
		k.C('stone', 0, -16, 0, 12, 48, 12); k.C('stone', 0, -16, 0, 9, 14, 15, [0, 45, 0]);
		k.C('stone', 0, 29, 0, 14, 3, 14); for (const z of [-5, 4]) k.B('stone', -6, 32, z, 12, 4, 2);
	}),
	r_gatepier: piece(k => {
		k.C('stone', 0, -16, 0, 16, 48, 16); k.C('stone', 0, -16, 0, 12, 18, 18, [0, 45, 0]);
		k.C('stone', 0, 12, 0, 17, 3, 17); k.C('stone', 0, 29, 0, 18, 3, 18);
		for (const [x, z] of [[-8, -8], [4, -8], [-8, 4], [4, 4]]) k.B('stone', x, 32, z, 4, 6, 4);
	}),
	// a great turret, 2 x 2 tiles from its anchor (x, z -8..24): riverbed to a steep slate spire, windows a unit's size
	r_turret: piece(k => {
		k.B('stone', -7, -16, -7, 30, 86, 30);
		k.B('stone', -8, -16, -8, 32, 20, 32); k.B('stone', -8, 12, -8, 32, 4, 32); k.B('stone', -8, 29, -8, 32, 4, 32);
		for (const x of [-1, 11]) { k.B('soot', x, 44, 23, 6, 13, 1); k.B('stone', x - 1, 57, 22, 8, 3, 3); k.B('stone', x - 1, 42, 22, 8, 2, 3); }
		for (const x of [-8, 23]) k.B('soot', x, 44, 5, 1, 13, 6);
		for (const [x, z] of [[-6, 22], [4, 22], [14, 22]]) k.B('stone', x, 64, z, 5, 6, 3);
		k.B('stone', -9, 70, -9, 34, 6, 34); k.B('plank', -10, 76, -10, 36, 3, 36);
		[[34, 79], [28, 87], [22, 95], [16, 103], [10, 111], [4, 119]].forEach(([w, y]) => k.C('slate', 8, y, 8, w, 8, w));
		k.C('bark', 8, 127, 8, 2, 14, 2); k.B('banner', 9, 133, 7, 11, 7, 2);
	}),
	// the toll house behind the platform, 3 x 2: tall windows over the platform and a steep slate roof
	r_tollhouse: piece(k => {
		k.B('stone', -24, 14, -8, 48, 94, 30); k.B('stone', -25, 14, -9, 50, 6, 32);
		for (const x of [-18, -4, 10]) { k.B('soot', x, 78, 22, 8, 15, 1); k.B('stone', x - 1, 93, 21, 10, 3, 3); k.B('stone', x - 1, 76, 21, 10, 2, 3); }
		k.B('plank', -26, 104, -10, 52, 5, 34); for (const x of [-24, -9, 6, 21]) k.B('bark', x, 96, 22, 3, 8, 3);
		roofOn({ C: (m, x, y, z, w, h, d, r) => k.C(m, x, y, z + 7, w, h, d, r) }, 'slate', 'stone', 48, 36, 109);
		k.B('stone', 12, 116, -4, 8, 26, 8); k.B('stone', 11, 142, -5, 10, 3, 10);
	}),
	r_fallen: piece(k => { k.C('rock', -3, -14, 1, 10, 9, 9); k.C('stone', 4, -13, -4, 7, 6, 6); k.C('stone', 2, -14, 5, 9, 5, 5, [0, 25, 0]); }),
	// the toll platform, 3 x 3: an open stone floor at level 5 (y = 32), merlons round it, the east side open for the
	// stair, and one doorway a unit's size on the camp's side
	r_tolltower: piece(k => {
		k.B('stone', -24, -16, -24, 48, 78, 48); k.B('stone', -24, 62, -24, 48, 2, 48);
		k.B('stone', -26, -2, -26, 52, 6, 52); k.B('stone', -25, 36, -25, 50, 3, 50); k.B('stone', -25, 59, -25, 50, 2, 50);
		k.B('soot', -6, 16, 23, 12, 15, 2); k.B('soot', -4, 31, 23, 8, 2, 2);
		for (const x of [-9, 6]) k.B('stone', x, 16, 22, 3, 17, 4);
		for (const x of [-15, 13]) k.B('soot', x, 43, 23, 3, 11, 2);
		for (const x of [-24, -4, 16]) { k.B('stone', x, 64, -24, 8, 6, 4); k.B('stone', x, 64, 20, 8, 6, 4); }
		for (const z of [-12, 4]) k.B('stone', -24, 64, z, 4, 6, 8);
	}),
});

// where the bridge gave way. r_jag_<side>: the torn lip of a deck tile on the side that fell, teeth of uneven length
// reaching into the gap and courses hanging under them. `put(u, v)` turns "u out from the tile's middle, v along it".
const jag = put => piece(k => {
	for (const [v, out, y, h] of [[-8, 3, 29, 3], [-4, 1, 29, 3], [0, 4, 28, 3], [4, 2, 29, 2]]) put(k, 8, y, v, out, h, 4);
	for (const [v, y, h] of [[-7, 22, 7], [0, 18, 10], [4, 25, 4]]) put(k, 5, y, v, 3, h, 3);
});
Object.assign(PIECES, {
	r_jag_w: jag((k, u, y, v, w, h, d) => k.B('stone', -u - w, y, v, w, h, d)), r_jag_e: jag((k, u, y, v, w, h, d) => k.B('stone', u, y, v, w, h, d)),
	r_jag_n: jag((k, u, y, v, w, h, d) => k.B('stone', v, y, -u - w, d, h, w)), r_jag_s: jag((k, u, y, v, w, h, d) => k.B('stone', v, y, u, d, h, w)),
	// what fell: a heap on the riverbed breaking the water
	r_heap: piece(k => {
		k.C('stone', -2, -16, 1, 13, 16, 12, [0, 20, 0]); k.C('rock', 4, -14, -4, 9, 12, 8); k.C('stone', -4, -6, -3, 7, 9, 6, [0, -30, 0]);
		k.C('stone', 3, -5, 5, 8, 5, 6, [0, 45, 0]); k.C('stone', 0, 0, 0, 5, 4, 4, [0, 10, 0]);
	}),
	// a length of deck that came down whole, one end still caught high, the other in the water
	r_slab: piece(k => { k.C('stone', 0, 4, 0, 40, 4, 13, [0, 0, 45]); k.C('stone', -13, -12, 1, 9, 12, 11); k.C('stone', 11, 19, 0, 4, 5, 13, [0, 0, 45]); }),
});

// the camp's gatehouse: the toll tower mirrored for the west side, and the arch that joins the pair over the road.
// The arch is 7 x 2 tiles (anchor: its middle, the nearer row): a leg a tile wide at each end, five tiles of road under
// it, its top walked at level 6 (y = 40) between the two platforms.
Object.assign(PIECES, {
	r_tolltower_w: mirror(PIECES.r_tolltower), r_tollhouse_w: mirror(PIECES.r_tollhouse),
	// a humped stone bridge between the two towers, 7 x 2 tiles: an end tile at the towers' level 5 (y = 32), five tiles
	// risen to level 6 (y = 40), one round arch under them over the road, the parapet climbing with the deck
	r_gatearch: piece(k => {
		for (const x of [-56, 40]) { k.B('stone', x, -16, -24, 16, 77, 32); k.B('stone', x, 61, -24, 16, 3, 32); k.B('stone', x - 1, 40, -25, 18, 4, 34); }
		for (let x = -40; x < 40; x += 4) {
			const y = 44 + Math.round(21 * Math.sqrt(Math.max(0, 1 - (x + 2) * (x + 2) / 1600)));
			for (const z of [-24, 3]) { k.B('stone', x, y, z, 4, 69 - y, 5); k.B('stone', x, y - 2, z - 1, 4, 3, 7); }
		}
		k.B('stone', -40, 69, -24, 80, 3, 32);
		for (const z of [-24, 5]) {
			k.B('stone', -40, 72, z, 80, 3, 3); for (let x = -37; x < 36; x += 11) k.B('stone', x, 75, z, 5, 4, 3);
			for (const x of [-56, 40]) { k.B('stone', x, 64, z, 16, 3, 3); k.B('stone', x + 5, 67, z, 6, 4, 3); }
		}
	}),
});

// ---------------------------------------------------------------- the cliff crossroads: a gorge, a rock, four bridges
// c_slab / c_rail_*: one deck tile and the railing outside each of its sides; zero is the deck's walking surface
const brail = side => piece(k => {
	const B = (a, y, w, h, t, d) => {
		if (side === 'w' || side === 'e') k.B('stone', side === 'w' ? -8 - d - t : 8 + t, y, a, d, h, w);
		else k.B('stone', a, y, side === 'n' ? -8 - d - t : 8 + t, w, h, d);
	};
	B(-8, -3, 16, 3, 0, 3); B(-8, 8, 16, 2, 0, 3);
	for (const a of [-3, 1, 5]) B(a, 0, 2, 8, 0.5, 2);
	B(-8, 0, 3, 12, -0.5, 4);
});
Object.assign(PIECES, {
	c_slab: piece(k => { k.B('stone', -8, -3, -8, 16, 3, 16); }),
	c_rail_w: brail('w'), c_rail_e: brail('e'), c_rail_n: brail('n'), c_rail_s: brail('s'),
	// the arches under a bridge three and four tiles long, down to the gorge floor
	c_arch3: bay(3, -56, [3, -8], -3), c_arch4: bay(4, -56, [3, -8], -3),
	// the gate fortress on the rock, 7 x 3 (anchor: its middle): a tower two tiles wide each side with its floor at level
	// 10 (y = 72) and a spired turret on the back row, and an arch between them over the north bridge's end
	c_gatefort: piece(k => {
		for (const s of [-1, 1]) {
			const x = s < 0 ? -56 : 24;
			k.B('stone', x, -16, -24, 32, 86, 48); k.B('stone', x, 70, -24, 32, 2, 48);
			for (const y of [46, 66]) k.B('stone', x - 1, y, -9, 34, 3, 34);
			for (const wx of [x + 6, x + 22]) { k.B('soot', wx, 52, 23, 4, 10, 2); k.B('stone', wx - 1, 62, 23, 6, 2, 2); }
			for (const px of [x, x + 13, x + 26]) k.B('stone', px, 72, 24, 6, 6, 3);
			for (const z of [-4, 9]) k.B('stone', s < 0 ? x - 3 : x + 32, 72, z, 3, 6, 8);
			// the turret: windows a unit's size, a jetty, a steep spire and a banner
			k.B('stone', x + 1, 72, -25, 30, 46, 17);
			k.B('soot', x + 12, 72, -9, 9, 20, 1.5); k.B('stone', x + 10, 92, -9, 13, 3, 2);
			k.B('soot', x + 12, 100, -9, 8, 12, 1.5);
			k.B('plank', x - 1, 118, -27, 34, 4, 22);
			[[30, 122], [24, 131], [18, 140], [12, 149], [6, 158]].forEach(([w, y]) => k.C('slate', x + 16, y, -16, w, 9, Math.round(w * 0.6) + 2));
			k.C('bark', x + 16, 167, -16, 2, 12, 2); k.B('banner', x + 17, 171, -17, 12, 8, 2);
		}
		// flat over the way through, so a unit (about 1.6 tiles) walks under: only a short corbel at each end
		for (const x of [-24, 20]) { k.B('stone', x, 62, -8, 4, 7, 16); k.B('stone', x < 0 ? x + 4 : x - 3, 66, -8, 3, 3, 16); }
		k.B('stone', -24, 69, -8, 48, 3, 16);
		for (const z of [-11, 8]) { k.B('stone', -24, 72, z, 48, 3, 3); for (const x of [-22, -9, 4, 17]) k.B('stone', x, 75, z, 6, 5, 3); }
		k.B('banner', -7, 69, 11, 14, 12, 1);
	}),
	// a river off the north cliff (level 8: y = 56), built from its source: it wells out of a cleft in an outcrop, runs
	// between rock banks to the lip, drops to a ledge, then drops wider into the pool (anchor: the tile under the lip)
	c_falls: piece(k => {
		k.C('rock', 0, 56, -52, 24, 16, 8); k.C('rock', -6, 72, -52, 11, 7, 7, [0, 22.5, 0]); k.C('rock', 7, 72, -53, 8, 4, 6);
		k.C('soot', 0, 56, -47.5, 10, 7, 1); k.C('fall', 0, 56, -47, 6, 5, 1);
		k.C('water', 0, 56, -27, 10, 1, 40); k.C('foam', 0, 56.5, -44, 8, 1.5, 4);
		for (const s of [-1, 1]) {
			for (const [z, h, d] of [[-45, 5, 9], [-18, 6, 9]]) k.C('rock', s * 8, 56, z + s * 2, 6, h, d, [0, s * 22.5, 0]);
			// the lip's shoulders, and the cliff stepping out under them
			k.C('rock', s * 10, 54, -10, 9, 12, 9, [0, s * 22.5, 0]);
			k.C('rock', s * 11, -12, -4, 9, 44, 9); k.C('rock', s * 10, 32, -5, 7, 22, 7, [0, s * 22.5, 0]); k.C('rock', s * 13, -12, 2, 7, 20, 6, [0, 45, 0]);
		}
		for (const [x, z] of [[-3, -33], [3, -30]]) k.C('rock', x, 54, z, 5, 3.5, 5, [0, 22.5, 0]);   // the ford's stepping stones
		k.C('fall', 0, 28, -6, 9, 29, 3); k.C('water', 0, 55, -8, 10, 2, 4);
		k.C('rock', 0, 14, -4, 15, 13, 9); k.C('water', 0, 27, -2, 13, 1, 7); k.C('foam', 0, 27.5, -5, 11, 3, 5);
		k.C('fall', 0, -12, 2, 13, 40, 3); k.C('fall', -2, -12, 4, 6, 37, 1);
		for (const [x, z, w] of [[-6, 4, 6], [0, 6, 9], [6, 3, 5]]) k.C('foam', x, -11, z, w, 5 + (w % 2), 5);
		for (const [x, z, w] of [[-11, 7, 5], [11, 8, 6]]) k.C('rock', x, -12, z, w, 7, w, [0, 45, 0]);
	}),
	// bare rock standing out of a cliff's face (against the north edge of its tile): a tall buttress and a low spur
	c_crag_a: piece(k => {
		k.C('rock', -1, -8, -4, 13, 22, 9); k.C('rock', 2, 12, -5, 10, 14, 7, [0, 22.5, 0]); k.C('rock', -2, 24, -6, 8, 12, 5);
		k.C('rock', 5, -8, 0, 6, 15, 6, [0, 45, 0]); k.C('rock', -6, -8, 1, 5, 9, 5, [0, -22.5, 0]);
	}),
	c_crag_b: piece(k => {
		k.C('rock', 0, -8, -5, 15, 16, 7); k.C('rock', -3, 7, -5, 8, 7, 6, [0, -45, 0]); k.C('rock', 4, -8, 0, 7, 10, 6, [0, 22.5, 0]);
	}),
});

// ---------------------------------------------------------------- the forest chapel: a great oak grown through it
// a round clump or bole: two crossed boxes and the same pair turned 45 degrees
const clump = (k, mat, x, y, z, r, h) => {
	const side = Math.round(r * 0.83);
	k.C(mat, x, y, z, r * 2, h, side); k.C(mat, x, y + 0.5, z, side, h - 1, r * 2);
	k.C(mat, x, y, z, r * 2 - 1, h - 1, side, [0, 45, 0]); k.C(mat, x, y + 0.5, z, side, h - 2, r * 2 - 1, [0, 45, 0]);
};
// a head of leaves: a core and a shell of smaller blocks at uneven sizes and heights, so no two read alike and none reads
// as a stack of plates. `seed` picks the shape
// a mass of leaves as square blocks (owner 2026-12-31: no disc-shaped leaves, "just like the rest"): a core box and lumps of
// uneven cubes on its sides and top, every one square to the axes, so no head reads as a plate or a round slab
const leafHead = (k, mat, x, y, z, r, h) => {
	const rnd = i => { const v = Math.sin((x * 3.1 + z * 7.7 + y) * 0.917 + i * 12.9898) * 43758.5453; return v - Math.floor(v); };
	k.C(mat, x, y, z, r * 1.5, h, r * 1.4);
	for (let i = 0; i < 6; i++) {
		const a = i / 6 * Math.PI * 2 + rnd(i), s = Math.max(4, Math.round(r * (0.55 + rnd(i + 10) * 0.35)));
		k.C(mat, x + Math.cos(a) * r * 0.72, y + (rnd(i + 20) - 0.6) * h * 0.5, z + Math.sin(a) * r * 0.72, s, Math.max(4, Math.round(h * (0.5 + rnd(i + 30) * 0.4))), s);
	}
	for (let i = 0; i < 3; i++) { const s = Math.max(4, Math.round(r * (0.5 + rnd(i + 40) * 0.3))); k.C(mat, x + (rnd(i + 50) - 0.5) * r, y + h * 0.45, z + (rnd(i + 60) - 0.5) * r, s, Math.max(3, Math.round(s * 0.6)), s); }
};
const foliage = (k, x, y, z, r, seed) => {
	const rnd = i => { const v = Math.sin(seed * 78.233 + i * 12.9898) * 43758.5453; return v - Math.floor(v); };
	leafHead(k, 'leaf', x, y - r * 0.45, z, r * 0.68, Math.round(r * 0.95));
	const n = Math.max(9, Math.round(r * 0.8));
	for (let i = 0; i < n; i++) {
		const a = (i + rnd(i) * 0.6) / n * Math.PI * 2, out = r * (0.62 + rnd(i + 20) * 0.34), s = Math.max(4, Math.round(r * (0.32 + rnd(i + 40) * 0.3)));
		const dy = (rnd(i + 60) - 0.55) * r * 0.95;
		k.C('leaf', x + Math.cos(a) * out, y + dy - s / 2, z + Math.sin(a) * out * 0.85, s, s, s);
	}
	for (let i = 0; i < Math.round(n * 0.5); i++) {
		const s = Math.max(4, Math.round(r * (0.25 + rnd(i + 100) * 0.25)));
		k.C('leaf', x + (rnd(i + 120) - 0.5) * r * 1.3, y + r * (0.3 + rnd(i + 140) * 0.22), z + (rnd(i + 160) - 0.5) * r, s, s, s);
	}
};
// a root column a unit stands on, its top at level L: bark down to the ground, the worn top paler
const rootStep = L => piece(k => {
	const top = (L - 1) * 8;
	k.B('bark', -8, -16, -8, 16, top + 14, 16); k.B('bark', -7, top - 2, -7, 14, 2, 14);
	for (const x of [-8, 3]) k.B('bark', x, -16, 7, 4, top + 10, 2);
	k.C('leaf', -5, top - 3, 8, 5, 3, 2);
});
Object.assign(PIECES, {
	c_root5: rootStep(5), c_root6: rootStep(6), c_root7: rootStep(7),
	// the oak, 7 x 4 tiles of bole (anchor: its middle, the third row from the back), a root floor at level 8 (y = 56)
	// five tiles wide and two deep before it, and a crown kept high and to the back
	c_oak: piece(k => {
		clump(k, 'bark', 0, -16, -10, 34, 112); clump(k, 'bark', -2, 92, -12, 27, 34);
		// buttress roots round the foot, and roots running out over the chapel floor (level 3: y = 16)
		for (const [x, z, w, h, d, r] of [[-44, 2, 18, 46, 20, 22.5], [44, 0, 18, 52, 20, -22.5], [-50, -24, 14, 30, 16, -22.5], [50, -26, 14, 34, 16, 22.5],
				[-32, 16, 14, 64, 14, 45], [33, 15, 14, 56, 14, 45]]) k.C('bark', x, -16, z, w, h, d, [0, r, 0]);
		for (const s of [-1, 1]) {
			[[48, 14, 22, 20], [58, 24, 18, 12], [65, 36, 17, 7], [68, 49, 15, 4]].forEach(([x, z, w, h], i) => k.C('bark', s * x, 6, z, w - i * 3, 10 + h, 10 - i, [0, s * 45, 0]));
			[[54, -6, 16, 14], [68, -10, 16, 8], [80, -9, 12, 4]].forEach(([x, z, w, h]) => k.C('bark', s * x, 6, z, w, 10 + h, 8, [0, s * 22.5, 0]));
			k.C('leaf', s * 56, 30, 20, 12, 4, 9); k.C('leaf', s * 66, 23, 36, 8, 3, 7);
		}
		// deep ridges in the bark, none the same
		for (const [x, y, w, h, z] of [[-27, 10, 5, 90, 19], [-19, 56, 4, 46, 23], [-13, 60, 6, 34, 24], [13, 56, 5, 52, 23], [21, 48, 7, 40, 22], [28, 8, 5, 84, 18], [-8, 92, 5, 28, 21], [7, 90, 6, 34, 20]])
			k.C('bark', x, y, z, w, h, 5, [0, x < 0 ? -22.5 : 22.5, 0]);
		// knotted burls
		for (const [x, y, z, r] of [[-30, 66, 14, 8], [31, 88, 8, 7], [-18, 96, 16, 5], [34, 30, 6, 8]]) { clump(k, 'bark', x, y, z, r, r + 3); k.C('soot', x, y + 3, z + r - 0.5, 4, 4, 1.5); }
		// the owl's hollow, ringed with swollen bark
		k.C('soot', -4, 66, 24.5, 12, 18, 2);
		for (const [x, y, w, h] of [[-12, 66, 5, 20], [4, 66, 5, 20], [-4, 84, 16, 6], [-4, 61, 18, 6]]) k.C('bark', x, y, 26, w, h, 4);
		k.C('hay', -4, 68, 25.5, 7, 9, 2); for (const x of [-6, -2]) k.C('flame', x, 73, 27, 2, 2, 1);
		// shelf fungi stepping up one side
		[[18, 58, 12], [24, 66, 9], [17, 75, 7], [26, 80, 11], [21, 92, 8], [27, 101, 6]].forEach(([x, y, w]) => { k.B('burlap', x - w / 2, y, 24, w, 2, 6); k.B('canvas', x - w / 2 + 1, y + 2, 24, w - 2, 1, 4); });
		// ivy winding up the other
		for (let i = 0; i < 30; i++) {
			const x = -20 + Math.sin(i * 0.55) * 8, y = 56 + i * 2.2, s = 3 + (i * 7) % 4;
			k.C('leaf', x + ((i % 3) - 1) * 3, y, 25 + (i % 2), s, s, 3);
		}
		k.B('soot', -36, -16, 24, 72, 62, 4);
		// the root floor in the fork: dark mossy bark on leaning, uneven roots
		k.B('bark', -40, 46, 24, 80, 8, 32); k.B('soot', -39, 54, 25, 78, 2, 30);
		for (const [x, z, w, d] of [[-31, 31, 15, 10], [-8, 47, 19, 11], [22, 33, 13, 13], [35, 50, 9, 8], [-33, 51, 11, 7], [8, 29, 9, 8], [18, 46, 8, 6], [-18, 38, 7, 9]]) k.B('leaf', x - w / 2, 54.5, z - d / 2, w, 2, d);
		for (const [x, z, w, h, d, r] of [[-35, 44, 15, 66, 17, -22.5], [-17, 38, 11, 66, 12, 22.5], [3, 46, 17, 62, 15, 0], [21, 36, 9, 66, 11, -22.5], [35, 45, 14, 66, 16, 22.5]]) {
			k.C('bark', x, -16, z, w, h, d, [0, 0, r / 2]); k.C('bark', x - r / 3, -16, z + 9, w + 4, 20, 12, [0, r, 0]);
		}
		k.C('bark', -9, 24, 50, 26, 8, 8, [0, 0, 22.5]); k.C('bark', 15, 14, 52, 22, 7, 7, [0, 0, -22.5]);
		for (const [x, w] of [[-38, 7], [-6, 11], [30, 8]]) k.C('leaf', x, 44, 56, w, 8, 3);
		// limbs, side boughs and their leaves
		for (const [x, y, z, w, r] of [[-46, 100, -16, 52, -22.5], [46, 108, -18, 52, 22.5], [-30, 130, -22, 34, -45], [30, 134, -24, 34, 45]]) k.C('bark', x, y, z, w, 12, 12, [0, 0, r]);
		k.C('bark', 0, 122, -18, 18, 30, 18);
		for (const s of [-1, 1]) {
			k.C('bark', s * 40, 88, 2, 34, 9, 9, [0, 0, s * 22.5]); k.C('bark', s * 59, 97, 2, 16, 6, 6); k.C('bark', s * 52, 100, 4, 4, 14, 4, [0, 0, -s * 22.5]);
			foliage(k, s * 70, 106, 2, 13, 3 + s); foliage(k, s * 56, 116, -4, 10, 9 + s);
			// moss beards
			for (const [x, y] of [[30, 84], [44, 90], [63, 94]]) { k.C('leaf', s * x, y, 6, 5, 5, 4); k.C('leaf', s * x + 1, y - 5, 6, 3, 5, 3); k.C('leaf', s * x, y - 9, 6, 2, 4, 2); }
		}
		// a nest in the east fork, a wild beehive under the west bough
		clump(k, 'hay', 46, 97, 4, 8, 4); k.C('soot', 46, 101, 4, 9, 1, 9); for (const x of [44, 48]) k.C('canvas', x, 101, 4, 3, 4, 3);
		k.C('bark', -48, 88, 8, 2, 8, 2); [[8, 83], [12, 78], [10, 73], [6, 69]].forEach(([w, y]) => k.C('hay', -48, y, 8, w, 5, w)); k.C('soot', -48, 75, 14.5, 3, 3, 1);
		// ferns, toadstools and flowers about the foot
		for (const s of [-1, 1]) for (const [x, z] of [[52, 34], [62, 6], [74, 22]]) {
			for (const [dx, dz, r] of [[0, 0, 0], [4, 2, 45], [-4, 1, -45]]) k.C('leaf', s * x + dx, 16, z + dz, 7, 5, 2, [0, r, 0]);
			k.C('canvas', s * x + s * 6, 16, z + 6, 2, 4, 2); k.C('flame', s * x + s * 6, 20, z + 6, 5, 2, 5);
			k.C('petal', s * x - s * 7, 16, z + 4, 3, 3, 3);
		}
		// crown: uneven heads of leaves, nothing lower than y 112 over the root floor
		[[0, 138, -18, 34], [-46, 130, -12, 27], [48, 134, -16, 29], [-82, 124, -20, 18], [86, 128, -24, 19], [-26, 150, -34, 26], [30, 156, -32, 24],
			[-4, 164, -22, 22], [-58, 132, -36, 22], [62, 128, -38, 20], [2, 130, -46, 30], [-28, 126, -2, 17], [32, 130, 0, 16]].forEach(([x, y, z, r], i) => foliage(k, x, y, z, r, i + 1));
	}),
	// one root thrown over the way (anchor: its middle): a leg a tile wide at each end, five tiles clear between them,
	// nothing under y 46: nearly two tiles over the path at level 3
	c_rootarch: piece(k => {
		for (const s of [-1, 1]) {
			k.C('bark', s * 48, -16, 0, 14, 66, 13); k.C('bark', s * 51, -16, 3, 13, 28, 13, [0, 45, 0]); k.C('bark', s * 46, -16, -5, 8, 40, 7, [0, s * 22.5, 0]);
			k.C('bark', s * 38, 46, 0, 14, 10, 12, [0, 0, -s * 22.5]);
			k.C('leaf', s * 44, 54, 3, 10, 5, 8);
		}
		for (const s of [-1, 1]) k.C('bark', s * 20, 52, s * 1, 32, 11, 11, [0, 0, -s * 22.5 / 2]);
		k.C('bark', 0, 57, 0, 22, 12, 12); k.C('bark', -26, 60, -3, 16, 5, 6, [0, 22.5, 0]); k.C('bark', 30, 55, 4, 5, 18, 5, [0, 0, -45]);
		for (const [x, y, w] of [[-22, 61, 14], [4, 68, 16], [27, 60, 9]]) k.C('leaf', x, y, 1, w, 4, 9);
		for (const x of [-30, -4, 18]) k.C('leaf', x, 47, 6, 3, 6, 2);
	}),
	// the fallen trunk from the bell tower to the oak, four tiles long (anchor: its west end), walked at level 8 (y = 56)
	c_log: piece(k => {
		k.B('bark', -9, 46, -7, 66, 9, 14); k.B('bark', -9, 48, -9, 66, 6, 18); k.B('plank', -8, 54, -6, 64, 2, 12);
		for (const x of [4, 27, 44]) k.B('leaf', x, 52, 7, 8, 4, 3);
		k.C('bark', 14, 38, -8, 4, 10, 4, [0, 0, 45]); k.C('bark', 38, 54, -10, 4, 14, 4, [-22.5, 0, 0]);
	}),
	// the broken bell tower, 3 x 3 (anchor: its middle): two rows of floor at level 8 (y = 56), the back row the belfry wall
	c_belltower: piece(k => {
		k.B('stone', -24, -16, -8, 48, 70, 32); k.B('stone', -24, 54, -8, 48, 2, 32);
		for (const y of [10, 40]) k.B('stone', -25, y, -9, 50, 3, 34);
		k.B('soot', -6, -16, 23, 12, 38, 2); k.B('stone', -9, 22, 23, 18, 4, 3);
		for (const x of [-14, 11]) k.B('soot', x, 34, 23.5, 3, 12, 1);
		k.B('stone', -24, -16, -24, 48, 72, 16);
		k.B('stone', -24, 56, -24, 12, 66, 12); k.B('stone', 12, 56, -24, 12, 44, 12);
		k.B('stone', -12, 56, -23, 24, 8, 8); k.B('stone', -12, 94, -23, 24, 10, 8); k.B('stone', -24, 104, -23, 16, 12, 8);
		k.C('soot', 0, 80, -19, 12, 12, 8); k.C('soot', 0, 78, -19, 15, 3, 10); k.C('bark', 0, 92, -19, 22, 3, 3);
		k.C('leaf', -16, 100, -13, 10, 18, 4); k.C('leaf', 18, 56, -12, 8, 14, 4);
		for (const z of [-3, 11]) k.B('stone', -27, 56, z, 3, 5, 8);
	}),
	// the spring (anchor: the crypt tile under its lip; the lip level 4, y = 24): it wells from a knot of roots three tiles
	// back, runs between mossy banks, over a lip and a ledge into the crypt's water
	c_spring: piece(k => {
		k.C('bark', 0, 24, -53, 22, 18, 8, [0, 22.5, 0]); k.C('bark', -7, 24, -50, 8, 24, 7); k.C('leaf', 2, 42, -53, 14, 5, 8);
		k.C('soot', 0, 24, -48.5, 9, 7, 1); k.C('fall', 0, 24, -48, 5, 5, 1);
		k.C('water', 0, 24, -28, 10, 1, 40); k.C('foam', 0, 24.5, -45, 8, 1.5, 4);
		for (const s of [-1, 1]) {
			for (const [z, h, d] of [[-45, 4, 9], [-18, 5, 9]]) k.C('rock', s * 8, 24, z + s * 2, 6, h, d, [0, s * 22.5, 0]);
			k.C('rock', s * 10, 20, -10, 8, 10, 8, [0, s * 22.5, 0]); k.C('rock', s * 11, -12, -4, 8, 34, 8);
		}
		for (const [x, z] of [[-3, -33], [3, -30]]) k.C('rock', x, 22, z, 5, 3.5, 5, [0, 22.5, 0]);
		k.C('water', 0, 23, -7, 10, 2, 4); k.C('fall', 0, 8, -6, 9, 17, 3);
		k.C('rock', 0, -8, -4, 14, 16, 9); k.C('water', 0, 8, -2, 12, 1, 6); k.C('foam', 0, 8.5, -4, 10, 3, 4);
		k.C('fall', 0, -12, 2, 12, 20, 3); for (const [x, z, w] of [[-5, 4, 6], [1, 6, 8], [6, 3, 5]]) k.C('foam', x, -11, z, w, 4, 5);
	}),
});

// ---------------------------------------------------------------- the forest chapel: the trees and the outlaws' roost
// a rope rail along one side of a platform whose floor is y: posts and a sagging rope
const roostRail = (k, side, y) => {
	for (const a of [-24, -9, 7, 22]) { if (side === 'n' || side === 's') k.B('bark', a, y - 4, side === 'n' ? -26 : 24, 2, 18, 2); else k.B('bark', side === 'w' ? -26 : 24, y - 4, a, 2, 18, 2); }
	if (side === 'n' || side === 's') { k.B('burlap', -24, y + 11, side === 'n' ? -25.5 : 24.5, 48, 1, 1); k.B('burlap', -24, y + 6, side === 'n' ? -25.5 : 24.5, 48, 1, 1); }
	else { k.B('burlap', side === 'w' ? -25.5 : 24.5, y + 11, -24, 1, 1, 48); k.B('burlap', side === 'w' ? -25.5 : 24.5, y + 6, -24, 1, 1, 48); }
};
// a plank floor three tiles square (anchor: its middle) on four rough poles at its corners, walked at level L
const roostFloor = (k, L) => {
	const y = (L - 1) * 8;
	k.B('bark', -24, y - 4, -24, 48, 2, 48); k.B('soot', -24, y - 2, -24, 48, 2, 48);
	for (let x = -18; x < 24; x += 7) k.B('bark', x, y - 0.5, -24, 1, 1, 48);
	for (const x of [-25, 21]) for (const z of [-25, 21]) {
		k.B('bark', x, -16, z, 4, y + 12, 4); k.B('burlap', x - 0.5, y - 8, z - 0.5, 5, 3, 5);
	}
	for (const x of [-23, 23]) for (const s of [-1, 1]) k.C('bark', x, y - 16, s * 15, 3, 3, 18, [s * 45, 0, 0]);
};
const rope = along => piece(k => {
	const B = (mat, a, y, c, w, h, d) => (along === 'x' ? k.B(mat, a, y, c, w, h, d) : k.B(mat, c, y, a, d, h, w));
	for (let a = -8; a < 8; a += 4) B('soot', a, -2, -7, 3, 2, 14);
	for (const c of [-9, 7]) { B('burlap', -8, -4, c, 16, 2, 2); B('burlap', -8, 12, c + 0.5, 16, 1, 1); B('burlap', -1, 0, c + 0.5, 1, 12, 1); B('bark', -8, -4, c, 2, 18, 2); }
});
Object.assign(PIECES, {
	c_rope_x: rope('x'), c_rope_z: rope('z'),
	// the high floor: a thatched lean-to behind it, plank shields to shoot from on the east, a hoist and the loot shelf
	c_roost_hi: piece(k => {
		roostFloor(k, 8); roostRail(k, 'n', 56); roostRail(k, 'e', 56);
		for (const [z, h] of [[-20, 11], [-5, 13], [11, 10]]) { k.B('plank', 26, 54, z, 2, h + 2, 10); k.B('iron', 28, 54 + h / 2, z + 3, 1, 4, 4); }
		for (const x of [-22, 18]) k.B('bark', x, 56, -36, 3, 30, 3);
		for (let i = 0; i < 4; i++) k.B('hay', -27, 84 + i * 3, -40 + i * 4, 52, 3, 6);
		k.B('burlap', -18, 52, -35, 12, 12, 10); k.B('plank', -2, 52, -35, 11, 11, 11); k.B('bark', -3, 57, -36, 13, 2, 13);
		k.B('bark', 20, 56, -22, 3, 30, 3); k.B('bark', 20, 83, -22, 24, 3, 3); k.B('burlap', 41, 40, -21, 1, 43, 1); k.C('burlap', 41.5, 31, -20.5, 9, 10, 9);
	}),
	// the low floor over the sunken pool: casks and a drying line
	c_roost_low: piece(k => {
		roostFloor(k, 6); roostRail(k, 'e', 40); roostRail(k, 'w', 40);
		for (const [x, z] of [[30, -14], [31, 4]]) { clump(k, 'plank', x, 30, z, 6, 13); for (const y of [33, 39]) clump(k, 'iron', x, y, z, 6.5, 1.5); }
		k.B('bark', 24, 36, -20, 14, 3, 34);
		for (const z of [-24, 22]) k.B('bark', -27, 40, z, 2, 30, 2);
		k.B('burlap', -26.5, 68, -23, 1, 1, 46); for (const [z, h] of [[-16, 11], [-3, 8], [10, 13]]) k.B('canvas', -27, 68 - h, z, 2, h, 8);
	}),
	// against the north edge of the anchor tile: from the ground of level 2 (y = 8) to the low floor
	c_ladder6: piece(k => { for (const x of [-6, 4]) k.B('bark', x, 8, -8, 2, 44, 2); for (let y = 12; y < 42; y += 5) k.B('plank', -5, y, -8, 10, 1, 1.5); }),
	// trees of the wood, each its own shape; zero is the ground they stand on
	c_tree_broad: piece(k => {
		clump(k, 'bark', 0, -4, 0, 6, 34); for (const [x, z] of [[-6, 4], [6, -3], [3, 6]]) k.C('bark', x, -2, z, 5, 9, 5, [0, 45, 0]);
		k.C('bark', -8, 28, 0, 6, 26, 6, [0, 0, 22.5]); k.C('bark', 8, 26, -1, 5, 30, 5, [0, 0, -22.5]); k.C('bark', 1, 30, -4, 4, 20, 4, [-22.5, 0, 0]);
		foliage(k, -15, 58, 0, 15, 21); foliage(k, 14, 66, -2, 17, 22); foliage(k, -1, 76, -8, 13, 23);
	}),
	c_tree_tall: piece(k => {
		clump(k, 'bark', 0, -4, 0, 5, 52); k.C('bark', 2, 44, 0, 6, 44, 6, [0, 0, -22.5 / 2]);
		for (const [x, y, r] of [[-9, 46, 22.5], [11, 62, -22.5]]) k.C('bark', x, y, 0, 18, 3, 3, [0, 0, -r]);
		foliage(k, -15, 54, 2, 10, 31); foliage(k, 18, 68, -1, 11, 32); foliage(k, 3, 92, 0, 15, 33); foliage(k, -7, 80, -6, 10, 34);
	}),
	c_tree_young: piece(k => {
		k.C('bark', 0, -2, 0, 4, 24, 4); k.C('bark', -3, 14, 0, 2, 12, 2, [0, 0, 45]);
		foliage(k, 0, 30, 0, 11, 41); foliage(k, -7, 24, 3, 6, 42);
	}),
	c_tree_dead: piece(k => {
		clump(k, 'bark', 0, -4, 0, 6, 30); for (const [x, z] of [[-6, 3], [6, 2], [0, -6]]) k.C('bark', x, -2, z, 5, 8, 5, [0, 45, 0]);
		k.C('bark', -2, 24, 0, 8, 28, 8, [0, 0, 22.5 / 2]); k.C('bark', -6, 48, 0, 5, 24, 5, [0, 0, 22.5]);
		for (const [x, y, w, r] of [[10, 40, 20, 45], [18, 52, 10, 22.5], [-18, 46, 18, -22.5], [-26, 54, 8, -45], [2, 66, 16, 45]]) k.C('bark', x, y, 0, w, 3, 3, [0, 0, r]);
		k.C('soot', -1, 16, 5.5, 4, 8, 1);
		for (const [x, y] of [[3, 20], [5, 32]]) k.B('burlap', x - 3, y, 5, 8, 2, 4);
	}),
	// a willow leaning over water: long falling sprays
	c_tree_willow: piece(k => {
		clump(k, 'bark', 0, -4, 0, 5, 26); k.C('bark', -5, 20, 0, 8, 24, 8, [0, 0, 22.5]); k.C('bark', -14, 40, 0, 18, 5, 5, [0, 0, 22.5]);
		foliage(k, -10, 52, 0, 16, 51);
		for (let i = 0; i < 12; i++) {
			const a = i / 12 * Math.PI * 2, x = -10 + Math.cos(a) * 16, z = Math.sin(a) * 13, len = 18 + (i * 7) % 15;
			k.C('leaf', x, 50 - len, z, 3, len, 3); k.C('leaf', x + 1, 50 - len - 4, z, 2, 4, 2);
		}
	}),
	// a great felled stump three tiles square (anchor: its middle), its top walked at level 5 (y = 32): the outlaws' table
	c_stump: piece(k => {
		k.B('bark', -23, -16, -23, 46, 46, 46); k.B('bark', -24, 28, -24, 48, 3, 48);
		// the cut face: bare wood in a thick bark rim, round growth rings and one split from the heart
		clump(k, 'hay', 0, 30, 0, 21, 2);
		[[17, 'bark'], [14, 'hay'], [10, 'bark'], [7, 'hay']].forEach(([r, mat], i) => clump(k, mat, 0, 31.5 + i / 2, 0, r, 1));
		k.C('soot', 0, 33, 0, 4, 1.5, 4); k.C('soot', 8, 33.5, -7, 20, 1, 1.5, [0, 45, 0]);
		for (const [x, z, w, h, r] of [[-23, 23, 12, 26, 45], [23, 22, 11, 20, 45], [-4, 24, 9, 22, 0], [14, 24, 6, 12, 22.5], [-24, 2, 8, 24, 22.5], [24, -6, 8, 18, -22.5]]) {
			k.C('bark', x, -16, z, w, h + 16, w, [0, r, 0]); k.C('bark', x * 1.2, -16, z * 1.2, w - 3, 20, w - 3, [0, r, 0]);
		}
		for (const [x, y] of [[-14, 20], [8, 12], [18, 24]]) k.C('leaf', x, y, 24, 7, 6, 2);
		k.B('bark', 20, 31, 20, 2, 12, 2, [0, 0, -22.5]); k.B('iron', 18, 31, 19, 6, 4, 4);   // an axe left in the corner
	}),
});

// ---------------------------------------------------------------- the village of the great mill. Ground levels: 5 behind
// (y = 32), 3 the square (y = 16), 2 in front (y = 8). Zero is the ground of level 1 unless said otherwise.
// a stepped pitched roof, its ridge running north-south (`ns`) or east-west, over a body w x d at height y
const pitched = (k, mat, cx, y, cz, w, d, rise, ns, gable = 'plaster') => {
	const span = ns ? w : d, steps = Math.max(3, Math.round(rise / 5));
	for (let i = 0; i < steps; i++) {
		const s = Math.round((span + 8) * (1 - i / steps)), h = Math.ceil(rise / steps);
		if (ns) { k.C(mat, cx, y + i * h, cz, s, h, d + 6); if (s > 8) k.C(gable, cx, y + i * h - 0.5, cz, s - 8, h, d + 7); }
		else { k.C(mat, cx, y + i * h, cz, w + 6, h, s); if (s > 8) k.C(gable, cx, y + i * h - 0.5, cz, w + 7, h, s - 8); }
	}
	k.C('bark', cx, y + rise, cz, ns ? 4 : w + 8, 3, ns ? d + 8 : 4);
	// the gable end toward the camera is timbered, or its steps read as a stack of slabs
	if (ns && gable === 'plaster') {
		const z = cz + d / 2 + 4;
		k.C('bark', cx, y, z, 3, rise - 2, 1.5); k.C('bark', cx, y, z, w - 4, 3, 1.5); k.C('bark', cx, y + Math.round(rise * 0.4), z, Math.round(w * 0.55), 3, 1.5);
		for (const s of [-1, 1]) k.C('bark', cx + s * Math.round(w * 0.2), y + 2, z, 3, Math.round(rise * 0.55), 1.5, [0, 0, s * 45]);
	}
};
// a window: a dark opening, frame, sill and mullion on the face at z (looking south)
const windowS = (k, x, y, z, w = 9, h = 11) => {
	k.C('soot', x, y, z, w, h, 1.5); k.C('bark', x, y + h, z, w + 4, 2, 2.5); k.C('stone', x, y - 2, z + 0.5, w + 4, 2, 3);
	k.C('bark', x, y, z + 0.5, 1, h, 1); for (const s of [-1, 1]) k.C('plank', x + s * (w / 2 + 2), y, z, 3, h, 2);
};
// a timber house w x d texels centred on the anchor, its ground at level L, its wall `H` high
const vhouse = (w, d, L, H, o) => piece(k => {
	const y = (L - 1) * 8, hw = w / 2, hd = d / 2;
	k.B('stone', -hw + 1, -16, -hd + 1, w - 2, y + 16 + 12, d - 2);
	k.B('plaster', -hw + 2, y + 12, -hd + 2, w - 4, H - 12, d - 4);
	for (const x of [-hw + 1, -3, hw - 5]) for (const z of [-hd + 1, hd - 5]) k.B('bark', x, y + 12, z, 4, H - 12, 4);
	for (const x of [-hw + 1, hw - 5]) k.B('bark', x, y + 12, -3, 4, H - 12, 4);
	for (const h of [12, Math.round(H * 0.55), H - 3]) k.B('bark', -hw, y + h, -hd, w, 3, d);
	for (const s of [-1, 1]) k.C('bark', s * (hw - 11), y + 14, hd - 1.5, 2, Math.round(H * 0.42), 2, [0, 0, s * 22.5]);
	// door, step, windows on both floors
	const dx = o.door || 0;
	k.C('plank', dx, y, hd - 0.5, 13, 27, 2); k.C('bark', dx, y + 27, hd, 17, 3, 3); k.C('iron', dx + 4, y + 13, hd + 1, 2, 2, 1); k.C('stone', dx, y, hd + 2, 17, 2, 4);
	for (const x of [-hw + 11, hw - 11]) { if (Math.abs(x - dx) > 12 && !(o.sign && x > 0)) windowS(k, x, y + 15, hd - 1.5); if (H > 40) windowS(k, x, y + Math.round(H * 0.55) + 7, hd - 1.5); }
	for (const s of [-1, 1]) for (const z of [-hd + 11, hd - 11]) k.C('soot', s * (hw - 1.5), y + 18, z, 1.5, 10, 8);
	pitched(k, o.roof, 0, y + H, 0, w - 2, d - 2, o.rise, o.ns);
	k.B('stone', hw - 14, y + H, -hd + 6, 8, o.rise + 4, 8); k.B('soot', hw - 13, y + H + o.rise + 4, -hd + 7, 6, 2, 6);
	if (o.vine) for (let i = 0; i < 16; i++) k.C('leaf', -hw + 3 + (i % 3) * 3, y + i * 2.5, hd - 1, 4 + (i % 2), 4, 3);
});
// a plank walk tile and the wooden rail on one of its sides; zero is its walking surface
const wrail = side => piece(k => {
	const ns = side === 'n' || side === 's', at = side === 'n' || side === 'w' ? -10 : 8;
	for (const a of [-8, 6]) { if (ns) k.B('bark', a, -3, at, 2, 15, 2); else k.B('bark', at, -3, a, 2, 15, 2); }
	for (const h of [6, 11]) { if (ns) k.B('bark', -8, h, at, 16, 2, 2); else k.B('bark', at, h, -8, 2, 2, 16); }
});
// a market stall: trestle, goods, four posts and a striped awning at the back half, so a unit beside it stays seen
const stall = goods => piece(k => {
	k.B('plank', -8, 7, -4, 16, 2, 10); for (const x of [-7, 5]) for (const z of [-3, 3]) k.B('bark', x, 0, z, 2, 7, 2);
	for (const x of [-8, 6]) k.B('bark', x, 0, -7, 2, 26, 2);
	k.B('stripe', -10, 26, -9, 20, 2, 8); k.B('stripe', -10, 23, -2, 20, 3, 2);
	for (const [x, z, mat, s] of goods) k.C(mat, x, 9, z, s, s - 1, s);
	k.C('burlap', 5, 0, 6, 6, 7, 5);
});
Object.assign(PIECES, {
	// the great mill, seven tiles by four (anchor: the second row from the back, middle): stone below, timber and plaster
	// above, a steep slate roof, a loft door with its hoist, a lower wing east over the wheel
	c_mill: piece(k => {
		k.B('stone', -56, -16, -24, 112, 64, 63);
		for (const y of [16, 44]) k.B('stone', -57, y, -25, 114, 3, 65);
		k.C('soot', -24, 16, 39.5, 20, 28, 2); k.C('plank', -24, 16, 40, 16, 26, 1.5); k.C('stone', -24, 44, 40, 26, 4, 3);
		for (const x of [-4, 14]) windowS(k, x, 26, 39);   // none left of the door: the sign hangs there
		k.B('plaster', -55, 47, -23, 110, 50, 61);
		for (let x = -56; x <= 52; x += 18) k.B('bark', x, 47, 36, 4, 50, 3);
		for (const y of [47, 72, 94]) k.B('bark', -57, y, -25, 114, 3, 65);
		for (let x = -52; x < 50; x += 36) { k.C('bark', x + 5, 49, 38, 2, 23, 2, [0, 0, -22.5]); k.C('bark', x + 31, 49, 38, 2, 23, 2, [0, 0, 22.5]); }
		for (const x of [-38, -20, 16, 34]) windowS(k, x, 78, 38.5);
		pitched(k, 'roof', 0, 97, 7, 108, 62, 40, false);   // red: blue roofs are for military and war buildings
		// the front gable with the loft door and hoist
		pitched(k, 'roof', -2, 106, 28, 36, 26, 30, true);
		k.B('plaster', -18, 97, 24, 32, 14, 17); k.C('soot', -2, 96, 41.5, 14, 18, 1.5); k.C('plank', -6, 96, 42, 6, 17, 1.5);
		k.B('bark', -4, 118, 38, 4, 4, 18); k.B('burlap', -2.5, 84, 53, 1, 34, 1); k.C('burlap', -2, 76, 53.5, 9, 9, 8);
		for (const x of [-48, 40]) { k.B('stone', x, 104, -8, 9, 44, 9); k.B('soot', x + 1, 148, -7, 7, 3, 7); }
		// age on it: ivy up the west corner, moss on the plinth, sacks and a spare millstone by the door
		for (let i = 0; i < 40; i++) k.C('leaf', -50 + Math.sin(i * 0.7) * 6 + (i % 3) * 2, 16 + i * 2, 39 + (i % 2), 4 + (i * 5) % 4, 4, 3);
		for (const [x, w] of [[-40, 12], [4, 9], [30, 14]]) k.C('leaf', x, 16, 40, w, 4, 3);
		for (const [x, h] of [[-40, 9], [-11, 8], [-6, 12]]) k.C('burlap', x, 16, 43, 7, h, 6);
		clump(k, 'stone', 6, 16, 42, 9, 4); k.C('soot', 6, 19, 42, 4, 2, 4);
	}),
	// the wheel (anchor: its race tile, under the mill's east end): facing the square, axle back into the wall
	c_wheel: piece(k => {
		const cy = 20, r = 23;
		for (const z of [-5, 3]) for (let i = 0; i < 16; i++) { const a = i * 22.5, rad = a * Math.PI / 180; k.C('bark', Math.cos(rad) * r, cy + Math.sin(rad) * r - 1.5, z, 10, 3, 2, [0, 0, a + 90]); }
		for (let i = 0; i < 4; i++) k.C('bark', 0, cy - 1.5, -1 + (i % 2), r * 2, 3, 2, [0, 0, (i - 1) * 45]);
		for (let i = 0; i < 16; i++) { const a = i * 22.5, rad = a * Math.PI / 180; k.C('plank', Math.cos(rad) * (r + 1), cy + Math.sin(rad) * (r + 1) - 1, -1, 5, 2, 11, [0, 0, a]); }
		k.C('iron', 0, cy - 4, 3, 8, 8, 4); k.C('bark', 0, cy - 3, -17, 6, 6, 34); k.B('stone', -5, -16, -26, 10, 40, 6);
		for (const x of [-13, 11]) k.C('foam', x, -8, 3, 9, 6, 8);
		k.C('fall', 20, 2, 1, 4, 12, 6);
	}),
	// the mill pond and its weir (anchor: the first race tile south of it; four tiles of pond to the north on level 5)
	c_weir: piece(k => {
		k.B('water', -22, 32, -70, 44, 1, 60);
		for (const s of [-1, 1]) { for (const [z, h, w] of [[-66, 6, 9], [-52, 4, 7], [-38, 7, 8], [-24, 4, 9]]) k.C('rock', s * 24, 30, z + s * 2, w, h, 13, [0, s * 22.5, 0]); k.B('stone', s < 0 ? -27 : 15, -16, -13, 12, 62, 10); }
		for (const x of [-18, -4, 14]) k.C('leaf', x, 32.5, -60 + Math.abs(x), 6, 1, 5);
		// the sluice: a plank gate in its frame, raised a little
		for (const x of [-14, 11]) k.B('bark', x, 32, -11, 3, 24, 4); k.B('bark', -16, 54, -11, 32, 4, 4); k.B('plank', -11, 37, -10, 22, 13, 2); k.B('iron', -1, 50, -10, 2, 12, 2); k.C('bark', 0, 60, -9, 14, 3, 3);
		k.B('stone', -15, 24, -12, 30, 8, 9);
		k.C('fall', 0, -12, -2, 22, 46, 3); k.C('fall', -3, -12, 0, 9, 40, 1);
		for (const [x, z, w] of [[-9, 3, 8], [0, 5, 11], [9, 2, 7]]) k.C('foam', x, -11, z, w, 5, 6);
	}),
	// the church tower, three tiles (anchor: its middle), on level 5, with a slate spire and a bell in its open top
	c_church: piece(k => {
		k.B('stone', -23, -16, -23, 46, 106, 46);
		for (const y of [32, 62, 86]) k.B('stone', -25, y, -25, 50, 4, 50);
		k.C('soot', 0, 32, 23.5, 16, 28, 1.5); k.C('plank', 0, 32, 24, 12, 26, 1); k.C('stone', 0, 60, 24, 20, 4, 3);
		windowS(k, 0, 70, 23, 8, 12);
		for (const x of [-22, 14]) for (const z of [-22, 14]) k.B('stone', x, 90, z, 8, 22, 8);
		k.B('stone', -23, 112, -23, 46, 6, 46); k.C('iron', 0, 98, 0, 14, 12, 14); k.C('iron', 0, 96, 0, 18, 3, 18); k.C('bark', 0, 110, 0, 40, 3, 4);
		[[48, 118], [40, 126], [32, 134], [24, 142], [16, 150], [8, 158]].forEach(([w, y]) => k.C('slate', 0, y, 0, w, 8, w));
		k.C('iron', 0, 166, 0, 2, 12, 2); k.C('iron', 0, 172, 0, 8, 2, 2);
		for (let i = 0; i < 18; i++) k.C('leaf', 17 + (i % 3) * 2, 32 + i * 3, 23, 4 + (i % 2), 4, 3);
	}),
	// graves in the churchyard, on the ground they stand on (zero is that ground)
	c_grave: piece(k => {
		for (const [x, z, h] of [[-4, -2, 12], [5, 3, 9]]) { k.C('stone', x, 0, z, 6, h, 2); k.C('stone', x, h, z, 4, 2, 2); k.C('bark', x, 0, z + 4, 7, 2, 5); }
		k.C('petal', -3, 2, 3, 3, 2, 3); k.C('leaf', 4, 0, 7, 5, 3, 4);
	}),
	c_house_tall: vhouse(48, 80, 3, 56, { roof: 'roof', rise: 30, ns: true, door: 0, vine: false }),
	c_house_low: vhouse(48, 48, 3, 38, { roof: 'hay', rise: 24, ns: false, door: -6, vine: true }),
	c_house_cot: vhouse(48, 48, 3, 34, { roof: 'roof', rise: 22, ns: true, door: 0, vine: true }),
	c_house_shop: vhouse(48, 48, 3, 34, { roof: 'roof', rise: 22, ns: true, door: -8, vine: false, sign: true }),
	c_house_back: vhouse(48, 48, 5, 36, { roof: 'slate', rise: 22, ns: false, door: 6, vine: false }),
	// the smithy, three tiles (anchor: its middle): a stone back with the forge, an open front under a pent roof
	c_smithy: piece(k => {
		k.B('stone', -23, -16, -23, 46, 62, 22);
		pitched(k, 'slate', 0, 46, -12, 44, 22, 18, false, 'stone');
		k.C('soot', -8, 16, -0.5, 18, 20, 1.5); k.C('flame', -8, 18, 0.5, 12, 7, 1); k.B('stone', -19, 36, -2, 22, 5, 5);
		k.B('stone', 8, 46, -18, 12, 40, 12); k.B('soot', 9, 86, -17, 10, 3, 10);
		k.B('stone', -24, -16, -1, 48, 32, 25);
		for (const x of [-23, 19]) k.B('bark', x, 16, 19, 4, 26, 4);
		for (let i = 0; i < 4; i++) k.B('plank', -26, 48 - i * 2.5, -2 + i * 7, 52, 2, 7);
		k.C('iron', -6, 16, 12, 6, 6, 6); k.C('iron', -6, 22, 12, 13, 4, 6); k.C('plank', 12, 16, 12, 10, 8, 10); k.C('water', 12, 24, 12, 8, 1, 8);
		for (const x of [2, 6, 10]) { k.C('bark', x, 26, 0, 2, 12, 1); k.C('iron', x, 36, 0, 4, 3, 2); }
	}),
	c_board: piece(k => { k.B('soot', -8, -3, -8, 16, 3, 16); for (const x of [-4, 3]) k.B('bark', x, -0.5, -8, 1, 1, 16); k.B('bark', -8, -5, -8, 16, 2, 3); k.B('bark', -8, -5, 5, 16, 2, 3); }),
	c_wrail_n: wrail('n'), c_wrail_s: wrail('s'), c_wrail_w: wrail('w'), c_wrail_e: wrail('e'),
	// a post under a walk: from the walking surface down eight levels
	c_post: piece(k => { for (const x of [-8, 5]) { k.B('bark', x, -64, -8, 3, 61, 3); k.C('bark', x < 0 ? x + 5 : x - 2, -14, -6.5, 2, 13, 2, [0, 0, x < 0 ? -45 : 45]); } }),
	// the covered bridge's little roof along its north side only, so whoever crosses stays seen
	c_canopy: piece(k => { for (const x of [-8, 6]) k.B('bark', x, 0, -10, 2, 30, 2); for (let i = 0; i < 3; i++) k.B('roof', -8, 34 - i * 3, -13 + i * 4, 16, 3, 5); k.B('bark', -8, 28, -10, 16, 2, 2); }),
	// a low stone bridge over the race, walked east to west; zero is its walking surface
	c_footbridge: piece(k => {
		k.B('stone', -9, -4, -8, 18, 4, 16);
		for (const x of [-9, 6]) k.B('stone', x, -26, -8, 3, 23, 16);
		for (const s of [-1, 1]) k.C('stone', s * 4, -8, 0, 6, 4, 16, [0, 0, -s * 22.5]);
		for (const z of [-10, 8]) { k.B('stone', -9, -3, z, 18, 8, 2); k.B('stone', -10, 5, z - 0.5, 20, 2, 3); }
	}),
	c_stall_bread: stall([[-5, 0, 'hay', 5], [1, 2, 'hay', 4], [5, -1, 'burlap', 5]]),
	c_stall_cloth: stall([[-5, 1, 'banner', 5], [0, -1, 'canvas', 6], [5, 2, 'leaf', 4]]),
	c_well: piece(k => {
		clump(k, 'stone', 0, 0, 0, 8, 9); k.C('water', 0, 9, 0, 9, 1, 9);
		for (const x of [-8, 6]) k.B('bark', x, 0, -1, 2, 24, 2); k.B('bark', -8, 18, -1, 16, 2, 2); k.C('burlap', 0, 12, 0, 1, 6, 1); k.C('plank', 0, 9, 0, 5, 4, 5);
		for (let i = 0; i < 3; i++) k.B('roof', -10, 24 + i * 2, -6 + i * 3, 20, 2, 12 - i * 6);
	}),
	c_cart: piece(k => {
		k.B('plank', -8, 8, -5, 16, 3, 11); for (const z of [-6, 5]) k.B('plank', -8, 11, z, 16, 5, 1);
		for (const z of [-7, 6]) { k.C('bark', -2, 1, z, 12, 12, 2); k.C('bark', -2, 1, z + 0.2, 12, 12, 2, [0, 0, 45]); k.C('iron', -2, 5, z + 0.5, 4, 4, 2); }
		for (const z of [-4, 3]) k.C('bark', 12, 7, z, 10, 2, 2, [0, 0, -22.5]);
		for (const [x, h] of [[-4, 8], [3, 6]]) k.C('burlap', x, 11, 0, 7, h, 7);
	}),
	c_fence: piece(k => { for (const x of [-7, -1, 5]) k.B('bark', x, 0, -1, 2, 11, 2); for (const y of [4, 8]) k.B('plank', -8, y, -0.5, 16, 2, 1); }),
	// washing strung between two poles, running north-south
	c_washing: piece(k => {
		for (const z of [-8, 6]) k.B('bark', -1, 0, z, 2, 30, 2); k.B('burlap', -0.5, 28, -8, 1, 1, 16);
		for (const [z, h, mat] of [[-6, 11, 'canvas'], [-1, 8, 'banner'], [3, 12, 'canvas']]) k.B(mat, -0.5, 28 - h, z, 1, h, 4);
	}),
});

// ---------------------------------------------------------------- the village's trades: signs outside, rooms inside
// a hanging sign: a dark board in a pale frame with a glyph in gold pixels (2 texels each), facing the camera, a lantern each
// side of the door. `rows` is the glyph; x / y / z is the board's middle bottom
const signBoard = (k, x, y, z, rows) => {
	const w = rows[0].length * 2 + 4, h = rows.length * 2 + 4;
	k.B('burlap', x - w / 2, y, z + 2, w, h, 2); k.B('soot', x - w / 2 + 1, y + 1, z + 3.5, w - 2, h - 2, 1);
	rows.forEach((row, j) => [...row].forEach((c, i) => { if (c === '#') k.B('gilt', x - w / 2 + 2 + i * 2, y + h - 4 - j * 2, z + 4.5, 2, 2, 1); }));
	for (const s of [-1, 1]) k.B('iron', x + s * (w / 2 - 3), y + h, z + 2.5, 1, 3, 1);
	k.B('bark', x - w / 2 - 1, y + h + 3, z, w + 2, 2, 2); k.B('bark', x - 1, y + h + 3, z, 2, 2, 5);
};
const lanterns = (k, y, z, gap) => { for (const s of [-1, 1]) { k.B('iron', s * gap - 0.5, y + 22, z, 1, 3, 1); k.C('flame', s * gap, y + 16, z + 1, 5, 6, 3); k.C('soot', s * gap, y + 22, z + 1, 6, 1.5, 4); } };
const cask = (k, x, y, z, r, h) => { clump(k, 'plank', x, y, z, r, h); for (const at of [2, h - 4]) clump(k, 'iron', x, y + at, z, r + 0.5, 1.5); };
const GLYPH = {
	tavern: ['.#.#.#..', '######..', '#....###', '#.##.#.#', '#.##.#.#', '#....###', '######..'],
	shop: ['..####..', '...##...', '..####..', '.######.', '##.##.##', '###..###', '.######.'],
	smithy: ['########', '.#######', '..#####.', '...###..', '...###..', '.######.', '########'],
};
Object.assign(PIECES, {
	// signs: each hangs flat beside its door at head height, so the door and the house front stay clear. Anchored on the
	// building's anchor tile; the offsets are that building's front
	c_sign_tavern: piece(k => {
		signBoard(k, -45, 32, 39, GLYPH.tavern);
		cask(k, -52, 16, 46, 5, 11);
	}),
	c_sign_shop: piece(k => {
		signBoard(k, 13, 30, 23, GLYPH.shop);
		k.B('plank', 11, 16, 25, 9, 8, 7); k.C('burlap', 20, 16, 29, 7, 9, 6);
	}),
	c_sign_smithy: piece(k => {
		signBoard(k, 13, 34, 39, GLYPH.smithy);
	}),
});
// the same smithy standing on the front step, one level lower
PIECES.c_smithy_front = PIECES.c_smithy.map(([m, f, t, r]) => [m, [f[0], f[1] - 8, f[2]], [t[0], t[1] - 8, t[2]], r]);

// a room's shell, 11 x 9 tiles, its floor at level 2 (y = 8)
const shell = wall => ({
	back: piece(k => {
		for (const s of [-1, 1]) {
			const x = s < 0 ? -88 : 24;
			k.B('stone', x, 8, -8, 64, 12, 6); k.B(wall, x, 20, -8, 64, 34, 4);
			for (const px of [x, x + 30, x + 60]) k.B('bark', px, 8, -6, 4, 48, 4);
			for (const wx of [x + 17, x + 47]) { k.C('bark', wx, 24, -4, 16, 22, 2); k.C('hay', wx, 26, -3, 12, 18, 1); k.C('bark', wx, 26, -2.5, 1.5, 18, 1); k.C('bark', wx, 35, -2.5, 12, 1.5, 1); }
		}
		k.B('bark', -88, 54, -9, 176, 5, 8); for (const x of [-26, 22]) k.B('bark', x, 8, -7, 4, 48, 5); k.B('bark', -26, 46, -7, 52, 5, 5);
		k.B('soot', -22, 8, -10, 44, 38, 1);
	}),
	side: piece(k => {
		k.B('stone', -2, 8, -72, 6, 10, 144); k.B(wall, -2, 18, -72, 4, 28, 144);
		for (let z = -72; z <= 68; z += 28) k.B('bark', -3, 8, z, 6, 40, 4);
		k.B('bark', -3, 46, -72, 7, 4, 144);
	}),
});
PIECES.c_in_back = shell('plaster').back; PIECES.c_in_side = shell('plaster').side;
PIECES.c_in_back_stone = shell('stone').back; PIECES.c_in_side_stone = shell('stone').side;

// furniture: each stands on its own tile, y = 0 is that floor
Object.assign(PIECES, {
	c_in_floor: piece(k => {
		k.B('stone', -88, -24, -72, 176, 29, 144); k.B('soot', -88, 5, -72, 176, 3, 144);
		for (let z = -66; z < 72; z += 9) k.B('bark', -88, 7.5, z, 176, 1, 1);
		for (let i = 0; i < 24; i++) k.B('bark', -84 + (i * 47) % 168, 7.5, -66 + 9 * ((i * 5) % 15), 1, 1, 9);
	}),
	// the way out of a room: three tiles of mat at the front, step on it to leave (anchor: its middle tile)
	c_in_doormat: piece(k => {
		k.B('hay', -24, 0, -7, 48, 1, 15); k.B('banner', -21, 0.5, -4, 42, 1, 9); k.B('hay', -18, 1, -1, 36, 1, 3);
		for (const x of [-26, 24]) k.B('bark', x, 0, -8, 2, 12, 16);
	}),
	c_f_counter: piece(k => { k.B('plank', -8, 0, -4, 16, 12, 9); k.B('bark', -9, 12, -5, 18, 3, 11); for (const x of [-7, 5]) k.B('bark', x, 0, 4.5, 2, 12, 1); }),
	c_f_bottles: piece(k => {
		k.B('bark', -8, 0, -7, 2, 34, 6); k.B('bark', 6, 0, -7, 2, 34, 6);
		for (const y of [8, 20, 32]) k.B('plank', -8, y, -7, 16, 2, 6);
		for (const [x, y, mat, h] of [[-4, 10, 'water', 7], [0, 10, 'leaf', 6], [4, 10, 'banner', 8], [-3, 22, 'hay', 6], [2, 22, 'water', 8], [-4, 34, 'canvas', 5], [3, 34, 'banner', 6]]) k.C(mat, x, y, -4, 3, h, 3);
	}),
	c_f_goods: piece(k => {
		k.B('bark', -8, 0, -7, 2, 34, 7); k.B('bark', 6, 0, -7, 2, 34, 7);
		for (const y of [4, 17, 30]) k.B('plank', -8, y, -7, 16, 2, 7);
		for (const [x, y, mat, w] of [[-3, 6, 'burlap', 7], [4, 6, 'canvas', 4], [-4, 19, 'banner', 4], [1, 19, 'hay', 5], [5, 19, 'leaf', 3], [-2, 32, 'canvas', 6], [4, 32, 'water', 4]]) k.C(mat, x, y, -3.5, w, 6, 5);
	}),
	c_f_table: piece(k => {
		k.B('plank', -7, 9, -4, 14, 2, 9); for (const x of [-5, 3]) k.B('bark', x, 0, -1, 2, 9, 3);
		for (const z of [-8, 6]) { k.B('plank', -7, 5, z, 14, 2, 3); for (const x of [-6, 4]) k.B('bark', x, 0, z + 0.5, 2, 5, 2); }
		for (const [x, z] of [[-4, 0], [3, 2]]) { k.C('hay', x, 11, z, 3, 4, 3); k.C('canvas', x, 15, z, 3, 1, 3); }
		k.C('burlap', 2, 11, -2, 5, 2, 4);
	}),
	c_f_casks: piece(k => { cask(k, -4, 0, -2, 5, 13); cask(k, 5, 0, 0, 4, 11); cask(k, -1, 13, -2, 4, 10); }),
	c_f_hearth: piece(k => {
		k.B('stone', -8, 0, -8, 16, 30, 7); k.B('soot', -5, 2, -2, 10, 13, 1.5); k.B('stone', -9, 16, -3, 18, 3, 4);
		k.C('flame', 0, 2, 0, 8, 6, 3); k.C('hay', 0, 2, 1, 4, 4, 2); k.C('bark', 0, 1, 1.5, 10, 2, 3); k.B('stone', -6, 30, -8, 12, 22, 5);
	}),
	c_f_crates: piece(k => { k.B('plank', -7, 0, -6, 10, 10, 10); k.B('plank', 0, 0, 2, 7, 7, 6); k.B('plank', -5, 10, -4, 8, 8, 8); for (const y of [0, 8]) k.B('bark', -7.5, y, -6.5, 11, 2, 11); }),
	c_f_sacks: piece(k => { for (const [x, z, w, h] of [[-4, -3, 8, 11], [4, -1, 7, 9], [-1, 4, 7, 7]]) { k.C('burlap', x, 0, z, w, h, w - 1); k.C('burlap', x, h, z, w / 2, 3, w / 2); } }),
	c_f_rug: piece(k => { k.B('banner', -8, 0, -7, 16, 1, 14); k.B('hay', -6, 0.5, -5, 12, 1, 10); k.B('banner', -4, 1, -3, 8, 1, 6); }),
	c_f_forge: piece(k => {
		k.B('stone', -8, 0, -8, 16, 13, 14); k.C('soot', 0, 13, -1, 12, 1, 9); k.C('flame', -1, 14, -1, 8, 3, 6); k.C('hay', 2, 14, 1, 3, 4, 3);
		k.B('stone', -7, 22, -8, 14, 8, 9); k.B('stone', -4, 30, -8, 8, 24, 6); for (const x of [-7, 5]) k.B('stone', x, 13, -7, 2, 9, 3);
	}),
	c_f_anvil: piece(k => { k.C('bark', 0, 0, 0, 9, 7, 8); k.C('iron', 0, 7, 0, 5, 4, 5); k.C('iron', 0, 11, 0, 12, 4, 6); k.C('iron', 8, 12, 0, 4, 2, 3); k.C('bark', -2, 15, 1, 2, 2, 9); }),
	c_f_rack: piece(k => {
		for (const x of [-8, 6]) k.B('bark', x, 0, -6, 2, 28, 2); for (const y of [8, 22]) k.B('plank', -8, y, -5, 16, 2, 2);
		for (const [x, h] of [[-4, 24], [0, 20], [4, 26]]) { k.C('bark', x, 2, -3, 2, h * 0.4, 1.5); k.C('iron', x, 2 + h * 0.4, -3, 4, 2, 2); k.C('iron', x, 4 + h * 0.4, -3, 2, h * 0.6, 1); }
	}),
	c_f_shields: piece(k => {
		k.B('plank', -8, 2, -8, 16, 30, 2);
		for (const [x, y, mat] of [[-4, 18, 'banner'], [4, 18, 'water'], [0, 5, 'leaf']]) { k.C(mat, x, y, -5.5, 7, 9, 1.5); k.C('iron', x, y + 3, -4.5, 3, 3, 1); k.C(mat, x, y - 2, -5.5, 4, 2, 1.5); }
	}),
});

// the tavern's stair and the quarters above. A stair or a bed covers its tile and the one to the south
Object.assign(PIECES, {
	// the stair of a two-floor room: three tiles rising north from its anchor, tops one, two and three levels over the
	// floor; the fourth step is the upper floor itself
	c_f_stair: piece(k => {
		[8, 16, 24].forEach((h, i) => {
			const z = -8 - i * 16;
			k.B('plank', -8, 0, z + 8, 16, h - 4, 8); k.B('plank', -8, 0, z, 16, h, 8);
			k.B('bark', -8, h, z, 16, 1, 7); k.B('bark', -8, h - 4, z + 8, 16, 1, 8);
		});
	}),
	c_f_bed: piece(k => {
		k.B('bark', -7, 0, -8, 14, 5, 31); k.B('canvas', -6, 5, -7, 12, 3, 29); k.B('banner', -7, 6, 5, 14, 3, 18); k.B('hay', -4, 8, -6, 8, 2, 6);
		k.B('bark', -7, 0, -8, 14, 15, 2); k.B('bark', -7, 0, 21, 14, 8, 2);
	}),
	c_f_chest: piece(k => { k.B('plank', -6, 0, -4, 12, 8, 8); k.B('bark', -7, 8, -5, 14, 3, 10); for (const x of [-5, 3]) k.B('iron', x, 0, -4.5, 2, 11, 9.5); }),
});

// the village's houses nobody can enter: thatch is how you tell. Four tiles square and turned side-on to the camera
// (door toward the street, ridge running across), so they differ at a glance from the houses that open, whose gables
// face you. Anchored on the tile north-west of the middle, hence the half-tile shift
const thatch = L => vhouse(64, 64, L, 36, { roof: 'hay', rise: 30, ns: true, door: -8, vine: true });
// a quarter turn about the upright axis: `to` is +1 when the door ends up facing east, -1 facing west
const turned = (cubes, to) => cubes.map(([m, f, t, r]) => {
	const xs = to > 0 ? [f[2], t[2]] : [-t[2], -f[2]], zs = to > 0 ? [-t[0], -f[0]] : [f[0], t[0]];
	return [m, [xs[0] + 8, f[1], zs[0] + 8], [xs[1] + 8, t[1], zs[1] + 8], r && (to > 0 ? [r[2], r[1], -r[0]] : [-r[2], r[1], r[0]])];
});
PIECES.c_house_thatch_e = turned(thatch(3), 1);
PIECES.c_house_thatch_w = turned(thatch(5), -1);   // the one on the church step

// the long red house, now the smithy: a forge chimney up its east side, the fire showing in a low window, a tool rail
// and a coal heap by the door
PIECES.c_house_smith = vhouse(48, 80, 3, 56, { roof: 'roof', rise: 30, ns: true, door: -4, vine: false, sign: true }).concat(piece(k => {
	k.B('stone', 22, -16, -6, 12, 118, 16); k.B('stone', 21, 40, -7, 14, 4, 18); k.B('stone', 23, 102, -5, 10, 4, 14); k.B('soot', 25, 106, -3, 6, 3, 10);
	k.C('flame', 28, 104, 2, 4, 6, 4);
	k.B('soot', 8, 18, 39, 13, 12, 1.5); k.C('flame', 14, 19, 40, 9, 6, 1); k.C('hay', 15, 19, 40.5, 4, 3, 1); k.B('stone', 6, 16, 39, 17, 3, 5);
	for (const [x, z, w, h] of [[26, 30, 12, 6], [29, 22, 8, 9]]) k.C('soot', x, 16, z, w, h, w - 2);
}));

// ---------------------------------------------------------------- a room's upper floor (shown only while you are on it).
// Heights are from level 1's ground, like the room's walls: the lower floor is y = 8, this one y = 40
const upperFloor = hole => piece(k => {
	const boards = (x, z, w, d) => { k.B('soot', x, 37, z, w, 3, d); for (let at = z + 6; at < z + d - 1; at += 9) k.B('bark', x, 39.5, at, w, 1, 1); k.B('bark', x, 34, z + d - 3, w, 3, 3); };
	const x0 = hole > 0 ? -72 : -56;   // the stairwell: a tile wide against one side, three deep
	boards(x0, -56, 128, 112);
	boards(hole > 0 ? 56 : -72, -56, 16, 48); boards(hole > 0 ? 56 : -72, 40, 16, 16);
	const rail = hole > 0 ? 54 : -56;
	for (const z of [-8, 8, 24, 38]) k.B('bark', rail, 40, z, 2, 12, 2);
	k.B('plank', rail, 50, -8, 2, 2, 48); k.B('plank', hole > 0 ? 54 : -72, 50, 40, 18, 2, 2);
});
const raised = (cubes, by) => cubes.map(([m, f, t, r]) => [m, [f[0], f[1] + by, f[2]], [t[0], t[1] + by, t[2]], r]);
Object.assign(PIECES, {
	c_up_floor_e: upperFloor(1), c_up_floor_w: upperFloor(-1),
	c_up_back: piece(k => {
		k.B('plaster', -88, 40, -9, 176, 40, 4);
		for (let x = -88; x <= 84; x += 28) k.B('bark', x, 40, -7, 4, 42, 4);
		for (const x of [-58, -30, 26, 54]) { k.C('bark', x, 50, -5, 16, 20, 2); k.C('hay', x, 52, -4, 12, 16, 1); k.C('bark', x, 52, -3.5, 1.5, 16, 1); k.C('bark', x, 60, -3.5, 12, 1.5, 1); }
		k.B('bark', -88, 80, -10, 176, 5, 8);
	}),
	c_up_side: piece(k => {
		k.B('plaster', -2, 40, -72, 4, 28, 144); for (let z = -72; z <= 68; z += 28) k.B('bark', -3, 40, z, 6, 30, 4);
		k.B('bark', -3, 68, -72, 7, 4, 144);
	}),
	// furniture standing on the upper floor
	c_up_bed: raised(PIECES.c_f_bed, 32), c_up_chest: raised(PIECES.c_f_chest, 32), c_up_table: raised(PIECES.c_f_table, 32),
	c_up_casks: raised(PIECES.c_f_casks, 32), c_up_rug: raised(PIECES.c_f_rug, 32),
});

// ---------------------------------------------------------------- the Fallen Giant (tools/scenes/generate.py)
// the trunk is laid slice by slice, one tile long and two wide (anchor: the north row), so a ravine of any width takes
// it. Zero is the walking surface; 12 texels thick, so a unit walks under it
const slice = extra => piece(k => {
	k.B('bark', -8, -3, -5, 16, 3, 26); k.B('bark', -8, -6, -9, 16, 4, 34); k.B('bark', -8, -9, -10, 16, 4, 36); k.B('bark', -8, -12, -5, 16, 3, 26);
	k.B('soot', -8, -0.5, -3, 16, 1, 22);
	for (const [x, z, w] of [[-8, -1, 11], [1, 5, 7], [-5, 10, 13], [-8, 15, 6], [2, 17, 6]]) k.B('bark', x, 0, z, w, 0.5, 1);
	k.B('soot', -8, -3, -8, 16, 1, 3); k.B('soot', -8, -3, 21, 16, 1, 3);
	for (const [x, y, w] of [[-8, -5, 9], [3, -8, 5], [-2, -11, 8]]) k.B('bark', x, y, 26, w, 1.5, 1);
	extra(k);
});
const flipX = cubes => cubes.map(([m, f, t, r]) => [m, [-t[0], f[1], f[2]], [-f[0], t[1], t[2]], r && [r[0], -r[1], -r[2]]]);
// the root plate torn out of the ground at the trunk's foot: a disc of soil and roots standing well over the walk
// (anchor: the tile off the trunk's west end; flipX gives the east one)
const rootPlate = piece(k => {
	const at = (u, v, out = 0) => [-2 + u * 0.707 + out * 0.707, v, 8 + u * 0.707 - out * 0.707];   // on a plane turned 45 degrees
	for (let u = -24; u <= 24; u += 6) {
		const h = Math.round(Math.sqrt(900 - u * u)), [x, , z] = at(u, 0);
		k.C('soot', x, 4 - h, z, 9, h * 2, 8, [0, -45, 0]);
	}
	for (let i = 0; i < 14; i++) {
		const a = i / 14 * Math.PI * 2, r = 29 + (i % 3) * 4, [x, y, z] = at(Math.cos(a) * r, 4 + Math.sin(a) * r, -3);
		k.C('bark', x, y - 3, z, 5, 6, 5, [0, -45, 0]);
		const [ix, iy, iz] = at(Math.cos(a) * r * 0.55, 4 + Math.sin(a) * r * 0.55, -5);
		k.C('bark', ix, iy - 2, iz, 6, 4, 4, [0, -45, 0]);
	}
	for (const [u, v] of [[-12, 12], [10, -8], [2, 20], [-6, -14], [16, 8]]) { const [x, y, z] = at(u, v, -6); k.C('rock', x, y, z, 6, 6, 5, [0, -45, 0]); }
	const [hx, , hz] = at(0, 0, -7); k.C('bark', hx, -4, hz, 14, 14, 7, [0, -45, 0]);
	k.C('leaf', -2, 33, 8, 12, 4, 12);
});
// the broken head of the tree (anchor: the tile off the trunk's east end): splinters and limbs, some still in leaf
const crown = piece(k => {
	for (const [x, y, z, w] of [[-6, -9, -4, 9], [-6, -5, 6, 14], [-6, -10, 16, 6]]) k.B('bark', -8, y, z, w, 6, 7);
	k.C('bark', 6, 2, -6, 20, 6, 6, [0, 0, 45]); k.C('bark', 8, -8, 20, 20, 5, 5, [0, -45, 0]); k.C('bark', 2, -2, 22, 5, 18, 5, [22.5, 0, 0]);
	foliage(k, 16, 18, -8, 13, 61); foliage(k, 14, -2, 26, 10, 62); foliage(k, 20, 2, 6, 9, 63);
});
Object.assign(PIECES, {
	c_gt_moss: slice(k => { for (const [x, y, w, h] of [[-7, -6, 7, 5], [2, -3, 5, 3]]) k.B('leaf', x, y, 24.5, w, h, 1.5); k.B('leaf', -5, -0.2, -6, 8, 1, 5); }),
	c_gt_fungi: slice(k => { [[-6, -9, 8], [0, -6, 6], [-3, -3, 5]].forEach(([x, y, w]) => { k.B('burlap', x, y, 25, w, 1.5, 5); k.B('canvas', x + 1, y + 1.5, 25, w - 2, 1, 3); }); }),
	c_gt_stub: slice(k => { k.C('bark', -1, -1, -10, 5, 18, 5, [-22.5, 0, 0]); k.C('bark', 2, 13, -14, 3, 9, 3, [-45, 0, 0]); foliage(k, 3, 24, -16, 7, 64); }),
	c_gt_root_w: rootPlate, c_gt_root_e: flipX(rootPlate),
	c_gt_crown_e: crown, c_gt_crown_w: flipX(crown),
	// stones packed under the trunk where it rests on a bank (zero: the ground)
	c_gt_chock: piece(k => { for (const [x, z, w, h] of [[-4, -2, 8, 5], [4, 2, 6, 4], [0, 4, 5, 3]]) k.C('rock', x, 0, z, w, h, w - 1); k.C('bark', 0, 3, 0, 4, 5, 4); }),
	// a smaller fallen trunk over the stream, one tile wide (zero: the walking surface)
	c_log_ford: piece(k => { k.B('bark', -8, -6, -6, 16, 6, 12); k.B('bark', -8, -5, -7, 16, 4, 14); k.B('soot', -8, -0.5, -5, 16, 1, 10); k.B('leaf', -4, -3, 7, 5, 3, 1); }),
	c_root3: rootStep(3), c_root4: rootStep(4),
});

// ---------------------------------------------------------------- the two landscapes of the Fallen Giant
Object.assign(PIECES, {
	// the mountain's fall (anchor: the chasm tile it lands in; zero = level 1's ground): a spring high in the rock at the
	// fifth tile back (level 10, y = 72), a pool on a shelf (y = 48), a second shelf (y = 24), then into the deep
	c_mt_falls: piece(k => {
		k.C('rock', 0, 56, -74, 34, 34, 10); k.C('rock', -13, 88, -72, 14, 10, 8, [0, 22.5, 0]); k.C('rock', 12, 86, -73, 12, 8, 8, [0, -22.5, 0]);
		k.C('soot', 0, 72, -68.5, 12, 10, 1); k.C('fall', 0, 72, -68, 8, 7, 1); k.C('water', 0, 72, -62, 10, 1, 12);
		k.C('fall', 0, 48, -56, 10, 24, 3); k.C('water', 0, 71, -57, 11, 2, 4);
		// the pool on its shelf
		k.C('rock', 0, 30, -44, 44, 17, 26); k.C('water', 0, 47.5, -44, 32, 1, 20); k.C('foam', 0, 48, -52, 14, 3, 6);
		for (const [x, z, w, h] of [[-20, -50, 10, 12], [20, -46, 11, 9], [-18, -33, 8, 6], [17, -33, 9, 7]]) k.C('rock', x, 45, z, w, h, w, [0, 22.5, 0]);
		k.C('fall', -2, 24, -31, 14, 24, 3); k.C('water', -2, 46, -33, 14, 2, 4);
		k.C('rock', 0, 6, -22, 36, 17, 18); k.C('water', 0, 23.5, -20, 26, 1, 14); k.C('foam', -2, 24, -27, 16, 3, 5);
		// the long last drop, widening, with a thinner thread beside it
		k.C('fall', 0, -20, -8, 20, 44, 3); k.C('fall', -3, -20, -5, 11, 40, 1); k.C('fall', 13, -20, -10, 4, 36, 2); k.C('water', 0, 22, -10, 20, 2, 5);
		for (const [x, z, w] of [[-10, -3, 9], [0, 0, 13], [11, -4, 8], [4, 6, 6]]) k.C('foam', x, -13, z, w, 6, 7);
		for (const s of [-1, 1]) { k.C('rock', s * 21, -16, -10, 12, 48, 12, [0, s * 22.5, 0]); k.C('rock', s * 23, 24, -26, 12, 34, 14); k.C('rock', s * 22, 56, -56, 12, 26, 16, [0, s * 22.5, 0]); }
		for (const [x, y, z] of [[-24, 58, -24], [23, 32, -8], [-22, 80, -62]]) k.C('leaf', x, y, z, 8, 5, 7);
	}),
	// the old rock bridge, one tile of it (zero = walking surface): the ends thick, the middle thin
	c_rb_end: piece(k => {
		k.B('rock', -8, -6, -8, 16, 6, 16); k.B('rock', -8, -16, -7, 12, 10, 14); k.B('rock', -8, -26, -5, 7, 10, 10);
		k.B('leaf', -7, -0.5, -8, 6, 1, 4); k.C('rock', 5, -9, 4, 5, 4, 5, [0, 22.5, 0]);
	}),
	c_rb_mid: piece(k => {
		k.B('rock', -8, -5, -8, 16, 5, 16); k.B('rock', -8, -8, -6, 16, 3, 11); k.C('rock', -3, -11, 2, 6, 4, 6, [0, 45, 0]);
		k.C('leaf', 4, -2, 8, 5, 4, 2); k.B('leaf', 1, -0.5, -8, 5, 1, 3);
	}),
	// roots of the giant hanging down a rock face (against the north edge of its tile; zero = the ground it stands on)
	c_roots_hang: piece(k => {
		for (const [x, h, lean] of [[-6, 30, 0], [-1, 22, 22.5], [3, 34, -22.5], [6, 18, 0]]) k.C('bark', x, 2, -6, 2, h, 2, [0, 0, lean / 2]);
		k.C('leaf', -4, 24, -6, 6, 4, 4); k.C('leaf', 5, 12, -6, 4, 3, 3);
	}),
	// the river pouring in at the back, three tiles wide (anchor: the water tile below; the lip at level 4, y = 24)
	c_cascade: piece(k => {
		k.C('water', 0, 24, -32, 44, 1, 48);
		k.C('fall', 0, 12, -8, 44, 13, 3); k.C('rock', 0, -8, -6, 46, 21, 8); k.C('water', 0, 12, -2, 42, 1, 7); k.C('foam', 0, 12.5, -5, 36, 3, 4);
		k.C('fall', 0, -10, 2, 40, 23, 3);
		for (const [x, w] of [[-17, 9], [-6, 11], [5, 8], [15, 10]]) k.C('foam', x, -11, 5, w, 5, 7);
		for (const x of [-24, -9, 10, 24]) k.C('rock', x, 6, -7, 7, 21 + (Math.abs(x) > 20 ? 8 : 0), 9, [0, 22.5, 0]);
		for (const s of [-1, 1]) { k.C('rock', s * 28, -10, -26, 12, 46, 40); k.C('leaf', s * 28, 36, -24, 10, 5, 12); }
	}),
	// white water over rock in one tile (zero = the water, level 0 of the map): stood on water tiles
	c_rapids: piece(k => {
		for (const [x, z, w, h] of [[-4, -3, 6, 5], [5, 2, 5, 4], [-2, 6, 4, 3]]) { k.C('rock', x, -2, z, w, h + 2, w - 1, [0, 22.5, 0]); k.C('foam', x + 1, 0, z + 4, w + 2, 1.5, 4); }
		k.C('foam', 2, 0, -6, 9, 1, 3);
	}),
	// smaller trunks and boughs jammed against the giant, water spilling over them (zero = the water)
	c_logjam: piece(k => {
		k.C('bark', -2, -1, 0, 26, 6, 6, [0, 22.5, 0]); k.C('bark', 2, 3, -3, 22, 5, 5, [0, -22.5, 0]); k.C('bark', 0, 1, 5, 18, 4, 4, [0, 45, 0]);
		k.C('bark', -6, 4, -2, 3, 12, 3, [22.5, 0, 22.5]); k.C('bark', 7, 3, 2, 3, 10, 3, [-22.5, 0, -22.5]); k.C('leaf', -9, 8, -4, 7, 5, 6);
		for (const [x, z, w] of [[-7, 7, 9], [6, 6, 8], [0, -8, 12]]) k.C('foam', x, 0, z, w, 2, 4);
	}),
	// the ferry the flood threw up on the island, heeled over (zero = the ground)
	c_ferry: piece(k => {
		k.C('plank', 0, 2, 0, 30, 3, 14, [0, 0, -22.5 / 2]); for (const z of [-7, 7]) k.C('plank', 0, 4, z, 32, 7, 2, [0, 0, -22.5 / 2]);
		for (const x of [-15, 15]) k.C('bark', x, 4 - x * 0.2, 0, 3, 8, 14, [0, 0, -22.5 / 2]);
		k.C('bark', 6, 6, -2, 2, 22, 2, [0, 0, -22.5]); k.C('burlap', -6, 5, 1, 7, 8, 7); k.C('plank', 4, 4, 2, 7, 7, 7, [0, 22.5, 0]);
		k.C('bark', -2, 6, 9, 22, 2, 2, [0, 22.5, 0]);
	}),
});

// pieces standing in the river are hung from level 1's ground, and the water lies a level below it
for (const n of ['c_rapids', 'c_logjam']) PIECES[n] = PIECES[n].map(([m, f, t, r]) => [m, [f[0], f[1] - 8, f[2]], [t[0], t[1] - 8, t[2]], r]);

// ---------------------------------------------------------------- natural rock: nothing here is a straight wall
const rand = seed => i => { const v = Math.sin(seed * 91.7 + i * 12.9898) * 43758.5453; return v - Math.floor(v); };
// a mass of rock from x0 to x1: uneven buttresses of leaning blocks, each as tall as `top(x)` says, bedded in two stones,
// with moss on the shelves where the blocks break
const massif = (k, x0, x1, z, depth, top, seed) => {
	const rnd = rand(seed);
	let x = x0, i = 0;
	while (x < x1) {
		const w = 9 + Math.round(rnd(i) * 11), h = Math.max(12, top(x + w / 2) + Math.round((rnd(i + 1) - 0.5) * 22));
		const d = depth * (0.7 + rnd(i + 2) * 0.5), push = Math.round((rnd(i + 3) - 0.35) * 9);
		let y = -20, j = 0;
		while (y < h) {
			const bh = 12 + Math.round(rnd(i * 7 + j) * 20), mat = rnd(i * 5 + j + 9) < 0.28 ? 'strata' : 'rock';
			const lean = rnd(i * 3 + j + 4) < 0.45 ? (rnd(j + i) < 0.5 ? 22.5 : -22.5) : 0;
			const shrink = Math.max(0, (y / h) - 0.45) * w * 0.7;
			k.C(mat, x + w / 2 + (rnd(i + j + 11) - 0.5) * 5, y, z + push + (rnd(i + j + 13) - 0.5) * 6 - (y / h) * 5,
				Math.round(w + 3 - shrink), Math.min(bh, h - y + 3), Math.round(d - (y / h) * 6), [0, lean, 0]);
			y += bh - 2; j++;
			if (rnd(i * 11 + j) < 0.3 && y < h) k.C('leaf', x + w / 2 + (rnd(j) - 0.5) * 6, y, z + push + d / 2 - 3, Math.round(w * 0.6), 3, 6);
		}
		k.C('leaf', x + w / 2, h, z + push - 2, Math.round(w * 0.5), 3, Math.round(d * 0.4));
		x += w - 1; i += 4;
	}
};
// a small pine rooted on rock
const cragPine = (k, x, y, z, s) => {
	k.C('bark', x, y, z, 3, s, 3);
	[[1, 0.35], [0.78, 0.65], [0.52, 0.95], [0.28, 1.2]].forEach(([w, at]) => k.C('leaf', x, y + s * at, z, Math.round(s * w), Math.round(s * 0.3), Math.round(s * w), [0, 45 * (at > 0.6 ? 1 : 0), 0]));
};
Object.assign(PIECES, {
	// the mountain itself (anchor: the middle tile of its front row, four tiles deep behind; zero = level 1's ground):
	// rock climbing to twice a tower's height, split by the cleft the river leaves it through, and the water coming down
	// in one long drop, a broken shelf, a second drop and a last wide one into the deep
	c_mountain: piece(k => {
		massif(k, -104, -16, -40, 28, x => 100 + Math.round(Math.max(0, -x - 20) * 0.55), 5);
		massif(k, 16, 104, -40, 28, x => 92 + Math.round(Math.max(0, x - 24) * 0.45), 9);
		massif(k, -22, 22, -54, 18, () => 112, 13);
		// shoulders stepping forward on each side of the falls
		massif(k, -66, -22, -16, 16, x => 40 + Math.round((-x - 22) * 0.5), 17);
		massif(k, 22, 66, -18, 16, x => 30 + Math.round((x - 22) * 0.4), 21);
		massif(k, -108, -66, -22, 22, () => 74, 23);
		massif(k, 66, 108, -24, 22, () => 62, 29);
		// the water
		k.C('soot', 0, 112, -44.5, 14, 9, 2); k.C('water', 0, 112, -42, 13, 2, 8);
		k.C('fall', 0, 58, -38, 12, 56, 3); k.C('fall', -2, 60, -36, 6, 52, 1); k.C('fall', 9, 66, -40, 3, 44, 2);
		k.C('rock', -2, 40, -32, 24, 18, 12); k.C('water', 0, 58, -30, 20, 1, 12); k.C('foam', 1, 58, -34, 16, 4, 7);
		for (const [x, z, w, h] of [[-13, -28, 8, 10], [12, -30, 9, 8]]) k.C('rock', x, 55, z, w, h, w, [0, 22.5, 0]);
		k.C('fall', 3, 28, -24, 17, 31, 3); k.C('fall', -9, 34, -26, 5, 25, 2); k.C('water', 3, 57, -26, 17, 2, 5);
		k.C('rock', 4, 6, -18, 30, 22, 13); k.C('water', 2, 28, -15, 24, 1, 10); k.C('foam', 3, 28, -20, 22, 4, 7);
		k.C('rock', -12, 26, -14, 9, 9, 9, [0, 45, 0]); k.C('rock', 16, 24, -13, 8, 7, 8, [0, 22.5, 0]);
		k.C('fall', -1, -22, -8, 27, 51, 3); k.C('fall', -6, -22, -5, 11, 47, 1); k.C('fall', 15, -22, -10, 5, 40, 2); k.C('water', 0, 27, -10, 26, 2, 5);
		for (const [x, z, w, h] of [[-15, -3, 11, 9], [-2, 1, 17, 7], [12, -4, 10, 10], [6, 6, 8, 5], [-9, 7, 7, 4]]) k.C('foam', x, -14, z, w, h, 8);
		for (const [x, y, z, s] of [[-86, 112, -42, 22], [-62, 108, -46, 17], [58, 104, -44, 20], [84, 108, -40, 24], [-44, 64, -16, 15],
				[46, 46, -18, 14], [-92, 74, -22, 18], [90, 62, -24, 17], [-28, 108, -52, 13], [30, 110, -52, 15]]) cragPine(k, x, y, z, s);
	}),
	// the river's falls (anchor: the water tile under them; zero = level 1's ground): the river forces through broken
	// rock in two unequal chutes and over shelves into the pool
	c_rockfall: piece(k => {
		massif(k, -66, -25, -22, 22, x => 46 + Math.round((-x - 25) * 0.35), 31);
		massif(k, 26, 66, -24, 22, x => 40 + Math.round((x - 26) * 0.4), 37);
		massif(k, -4, 8, -20, 16, () => 40, 41);   // the rock that splits the river
		massif(k, -28, 30, -40, 14, () => 18, 43);
		k.C('water', -16, 30, -30, 22, 1, 30); k.C('water', 19, 24, -28, 20, 1, 30);
		k.C('fall', -16, 8, -14, 19, 23, 3); k.C('rock', -17, -14, -8, 26, 22, 10); k.C('water', -16, 8, -4, 22, 1, 8);
		k.C('foam', -16, 8, -9, 19, 4, 6); k.C('fall', -13, -18, 0, 17, 27, 3);
		k.C('fall', 19, -2, -12, 15, 27, 3); k.C('rock', 20, -18, -6, 19, 16, 9, [0, 22.5, 0]); k.C('foam', 19, -2, -7, 15, 4, 6);
		k.C('fall', 21, -18, -1, 12, 17, 3);
		for (const [x, z, w, h] of [[-22, 4, 10, 7], [-9, 6, 13, 5], [4, 2, 8, 4], [20, 5, 14, 6], [30, 1, 7, 4]]) k.C('foam', x, -12, z, w, h, 7);
		for (const [x, z, w] of [[-27, 3, 11], [2, 6, 9], [33, 6, 10], [-3, -2, 7]]) k.C('rock', x, -16, z, w, 12, w - 2, [0, 22.5, 0]);
		for (const [x, y, z, s] of [[-52, 56, -24, 17], [-34, 46, -22, 12], [48, 52, -26, 16], [2, 40, -20, 10]]) cragPine(k, x, y, z, s);
	}),
	// broken rock lying at the foot of a cliff or in a shallow (zero = the ground): two shapes
	c_scree_a: piece(k => { for (const [x, z, w, h, r] of [[-3, -2, 9, 7, 22.5], [4, 3, 6, 4, 45], [3, -5, 5, 5, 0], [-5, 5, 4, 3, -22.5]]) k.C('rock', x, -2, z, w, h + 2, w - 1, [0, r, 0]); k.C('leaf', -3, 5, -2, 6, 2, 4); }),
	c_scree_b: piece(k => { for (const [x, z, w, h, r] of [[0, 0, 12, 4, 22.5], [2, -1, 6, 8, -22.5], [-6, 4, 4, 3, 45]]) k.C('rock', x, -2, z, w, h + 2, w - 3, [0, r, 0]); }),
});

// ---------------------------------------------------------------- the mossy brook (the owner's reference: a great
// mossed trunk over a calm stream between round boulders and old buttressed trees)
// a round boulder: squat stacked blocks drawing in toward the top, no two turned alike, moss lying on its crown
const boulder = (k, x, z, r, h, seed, y = -6) => {
	const rnd = rand(seed), tall = h - y;
	const lump = (lx, ly, lz, lr, lh) => clump(k, 'rock', lx, ly, lz, Math.max(3, Math.round(lr)), Math.max(3, Math.round(lh)));
	lump(x, y, z, r, tall * 0.55);
	lump(x + (rnd(1) - 0.5) * r * 0.5, y + tall * 0.3, z + (rnd(2) - 0.5) * r * 0.4, r * 0.76, tall * 0.5);
	lump(x + (rnd(3) - 0.5) * r * 0.7, y + tall * 0.62, z + (rnd(4) - 0.5) * r * 0.5, r * 0.46, tall * 0.38);
	lump(x + r * 0.7, y, z + r * 0.3 * (rnd(5) - 0.2), r * 0.45, tall * 0.4);
	lump(x - r * 0.65, y, z + r * 0.45, r * 0.34, tall * 0.28);
	for (let i = 0; i < 7; i++) {
		const w = Math.max(2, Math.round(r * (0.22 + rnd(i + 10) * 0.34)));
		k.C('leaf', x + (rnd(i + 20) - 0.5) * r * 1.1, y + tall * (0.5 + rnd(i + 30) * 0.46), z + (rnd(i + 40) - 0.3) * r * 0.9, w, 2, w, [0, rnd(i) < 0.5 ? 45 : 0, 0]);
	}
};
// one tile of the fallen trunk, two tiles wide, walked on its moss (zero = walking surface): round in section, the moss
// spilling down the side that faces the camera in tongues of different lengths
const mossLog = seed => piece(k => {
	const rnd = rand(seed);
	k.B('bark', -8, -3, -6, 16, 3, 28); k.B('bark', -8, -7, -10, 16, 5, 36); k.B('bark', -8, -13, -11, 16, 7, 39); k.B('bark', -8, -17, -7, 16, 5, 31); k.B('bark', -8, -19, -2, 16, 3, 20);
	k.B('moss', -8, -1, -7, 16, 2, 30);   // a texel proud of the bark, or the two tops flicker
	// one or two bare scars where the moss has slipped, a different place on each slice
	for (let i = 0; i < 2; i++) k.B('soot', -6 + Math.floor(rnd(i) * 7), 0.5, -4 + Math.floor(rnd(i + 3) * 18), 3 + Math.floor(rnd(i + 5) * 5), 0.5, 2 + Math.floor(rnd(i + 7) * 3));
	// the coat hanging over the near shoulder in uneven tongues
	let x = -8;
	for (let i = 0; x < 8; i++) {
		const w = Math.min(8 - x, 3 + Math.floor(rnd(i + 11) * 6)), drop = 1 + Math.floor(rnd(i + 17) * rnd(i + 19) * 12);
		k.B('moss', x, -3 - drop * 0.4, 22.5, w, 2 + drop * 0.4, 2.5); if (drop > 3) k.B('moss', x + 1, -3 - drop, 26.5, Math.max(1, w - 2), drop - 1, 2);
		x += w;
	}
	// a knot or a split in the bark below
	const kx = -6 + Math.floor(rnd(23) * 9);
	k.B('soot', kx, -14 + Math.floor(rnd(29) * 4), 28, 1, 5, 0.5);
	if (rnd(31) < 0.5) k.C('moss', -3 + rnd(37) * 6, 0, -7, 5, 3 + Math.floor(rnd(41) * 3), 5, [0, 45, 0]);
});
// a very old tree: roots flaring into buttresses, a trunk that bends as it rises, boughs and a high broad head
const elder = (lean, seed) => piece(k => {
	const rnd = rand(seed);
	for (let i = 0; i < 6; i++) {
		const a = i / 6 * Math.PI * 2 + rnd(i) * 0.6, dx = Math.cos(a), dz = Math.sin(a), turn = -Math.round(a * 180 / Math.PI / 22.5) * 22.5;
		[[8, 22, 8], [13, 11, 6], [18, 4, 4]].forEach(([out, tall, thick]) => k.C('bark', dx * out, -4, dz * out, 9, tall + 4, thick, [0, turn, 0]));
	}
	clump(k, 'bark', 0, -4, 0, 10, 40); clump(k, 'bark', lean * 3, 34, 0, 8, 30); clump(k, 'bark', lean * 8, 62, -2, 7, 30); clump(k, 'bark', lean * 10, 90, -4, 6, 26);
	for (let i = 0; i < 8; i++) k.C('bark', (rnd(i + 5) - 0.5) * 12, rnd(i + 9) * 50, 8 + rnd(i) * 2, 2, 18 + rnd(i + 2) * 20, 3);
	k.C('leaf', -7, 0, 9, 8, 14, 3); k.C('leaf', 6, 12, 8, 5, 18, 2);
	for (const [x, y, r] of [[-20, 78, 45], [22, 90, -45], [-12, 104, 22.5]]) k.C('bark', lean * 6 + x * 0.6, y, -2, 24, 5, 5, [0, 0, r]);
	foliage(k, lean * 10, 128, -4, 24, seed + 1); foliage(k, lean * 6 - 26, 106, 0, 16, seed + 2); foliage(k, lean * 8 + 28, 112, -6, 17, seed + 3);
});
Object.assign(PIECES, {
	c_ml_a: mossLog(71), c_ml_b: mossLog(72), c_ml_c: mossLog(73), c_ml_d: mossLog(74), c_ml_e: mossLog(75),
	// the foot of the trunk torn from the bank (anchor: the tile off its west end): a flare of roots gripping the ground
	c_ml_foot: piece(k => {
		for (const [y, z, d, h] of [[-14, -4, 24, 6], [-9, -11, 38, 10], [0, -6, 28, 5]]) k.B('bark', -4, y, z, 12, h, d);
		for (const [x, y, z, w, rz, ry] of [[-10, -8, -8, 20, 45, 22.5], [-12, -16, 6, 24, 22.5, 0], [-10, -6, 22, 20, 45, -22.5], [-14, -20, 14, 18, 0, -45], [-12, 2, 4, 16, -22.5, 0]]) k.C('bark', x, y, z, w, 5, 5, [0, ry, rz]);
		k.B('leaf', -6, 3, -6, 14, 3, 26); k.C('leaf', -10, 0, 20, 9, 6, 7);
	}),
	// its head at the other end: a bough curling up out of the moss, as in the reference
	c_ml_head: piece(k => {
		k.B('bark', -8, -11, -6, 12, 10, 28); k.B('leaf', -8, -2, -4, 10, 3, 24);
		for (const [x, y, w, r] of [[0, 2, 18, 45], [8, 14, 16, 67.5], [9, 28, 12, -67.5], [2, 35, 12, -22.5]]) { k.C('bark', x, y, 18, w, 6, 6, [0, 0, r]); k.C('leaf', x, y + 4, 18, w - 4, 3, 7, [0, 0, r]); }
		k.C('bark', 4, -2, -8, 16, 5, 5, [0, 22.5, 22.5]); k.C('leaf', 8, 0, -8, 8, 6, 7);
	}),
	c_boulder_a: piece(k => boulder(k, 0, 0, 8, 11, 81, -2)),
	c_boulder_b: piece(k => { boulder(k, -2, -1, 6, 8, 82, -2); boulder(k, 4, 4, 4, 4, 83, -2); }),
	// two tiles square (anchor: its north-west tile)
	c_boulder_big: piece(k => { boulder(k, 8, 6, 15, 22, 84, -2); boulder(k, -2, 15, 7, 9, 85, -2); boulder(k, 18, 17, 6, 8, 86, -2); }),
	// a stone in the stream to step on (zero = the walking surface)
	c_stepstone: piece(k => { clump(k, 'rock', 0, -12, 0, 7, 12); k.C('leaf', -3, -1, -4, 6, 1.5, 4, [0, 45, 0]); k.C('foam', 6, -9, 5, 5, 1.5, 4); }),
	c_elder_w: elder(1, 91), c_elder_e: elder(-1, 95),
	c_fern: piece(k => {
		for (let i = 0; i < 6; i++) { const a = i * 60; k.C('leaf', Math.cos(a * Math.PI / 180) * 4, 1 + (i % 2) * 2, Math.sin(a * Math.PI / 180) * 4, 8, 1.5, 3, [0, -Math.round(a / 22.5) * 22.5, 22.5]); }
		k.C('leaf', 0, 0, 0, 3, 5, 3);
	}),
	// the brook coming down behind (anchor: the water tile under it; zero = level 1's ground): three short steps among
	// round mossed boulders, low enough that the trunk stays the thing you see
	c_brook_falls: piece(k => {
		for (const [x, z, r, h, s] of [[-30, -30, 17, 52, 101], [30, -32, 18, 58, 102], [-48, -16, 14, 34, 103], [46, -14, 15, 38, 104], [2, -46, 20, 48, 105],
				[-24, -8, 10, 16, 106], [25, -6, 9, 14, 107], [-62, -34, 16, 46, 108], [62, -36, 17, 50, 109], [8, -18, 7, 22, 110]]) boulder(k, x, z, r, h, s, -14);
		k.C('water', -3, 33, -34, 20, 1, 16); k.C('fall', -6, 18, -26, 17, 16, 3); k.C('foam', -6, 18, -23, 16, 3, 6);
		k.C('water', -4, 19, -18, 24, 1, 14); k.C('fall', -9, 4, -11, 14, 16, 3); k.C('fall', 12, 2, -13, 8, 18, 2); k.C('foam', -8, 4, -8, 15, 3, 5);
		k.C('water', -2, 5, -5, 30, 1, 10); k.C('fall', -3, -12, 0, 24, 18, 3); k.C('fall', -10, -12, 2, 9, 16, 1);
		for (const [x, z, w] of [[-12, 4, 9], [-1, 6, 12], [10, 4, 8]]) k.C('foam', x, -11, z, w, 3, 6);
		for (const [x, y, z] of [[-44, 36, -14], [40, 40, -12], [-60, 48, -32], [58, 52, -34]]) foliage(k, x, y, z, 9, x);
	}),
});

// ---------------------------------------------------------------- the watchtower and what the siege left
// the broken watchtower, seven tiles wide and four deep five deep (z -56..24, its middle tile's row at -8..8), on a
// knoll walked at level 6 (y = 40). Open to the sky. Two floors can be stood on: the hall, torn open to the front, and
// the fighting top at level 14 (y = 104), two tiles deep, behind a crenellated parapet, reached by a ladder
const watchTower = piece(k => {
	const rnd = rand(203);
	// back and side walls, one solid body all the way up to the top floor, with its parapet
	k.B('stone', -56, 24, -40, 112, 94, 16);
	for (const x of [-56, 40]) k.B('stone', x, 24, -24, 16, 88, 32);
	for (const y of [24, 40]) { k.B('stone', -57, y, -41, 114, 4, 18); for (const x of [-57, 39]) k.B('stone', x, y, -24, 18, 4, 32); }
	// string courses round the three outer faces
	for (const y of [74, 98]) { k.B('stone', -58, y, -42, 116, 4, 3); for (const x of [-58, 55]) k.B('stone', x, y, -39, 3, 4, 47); }
	// merlons: the east back corner has fallen away
	for (let x = -56; x < 24; x += 19) k.B('stone', x, 118, -40, 11, 11, 9);
	k.B('stone', 22, 118, -40, 9, 5, 9);
	for (const z of [-26, -8]) k.B('stone', -56, 112, z, 9, 15, 11);
	k.B('stone', 47, 112, -8, 9, 15, 11); k.B('stone', 47, 112, -24, 9, 6, 8);
	// the broken front of the side walls steps down
	for (const x of [-56, 40]) { k.B('stone', x, 24, 8, 16, x < 0 ? 52 : 40, 8); k.B('stone', x, 24, 16, 16, x < 0 ? 34 : 26, 8); k.B('stone', x + 3, 104, 8, 9, 6, 4); }
	// the top floor: a thick stone deck from wall to wall, its torn front edge and what is left of the front parapet
	k.B('stone', -40, 96, -24, 80, 8, 32);
	for (const [x, w] of [[-34, 9], [-12, 14], [20, 8]]) k.B('stone', x, 92, 4, w, 4, 4);
	for (const x of [-40, 32]) k.B('stone', x, 86, -24, 8, 10, 28);
	for (const [x, w, h] of [[-40, 10, 8], [-14, 5, 4], [31, 9, 7]]) k.B('stone', x, 104, 4, w, h, 4);
	// the hall's openings in the back wall: a door and two lights below, windows above
	k.C('soot', -4, 40, -23.5, 18, 22, 1.5); k.C('stone', -4, 62, -23, 24, 4, 3);
	for (const [x, y, h] of [[-28, 45, 13], [26, 45, 13], [-24, 70, 13], [2, 70, 13], [28, 70, 13]]) {
		k.C('soot', x, y, -23.5, 9, h, 1.5); k.C('stone', x, y + h, -23, 13, 3, 3); k.C('stone', x, y - 3, -23, 13, 3, 4);
	}
	// arrow slits on the outer side and back faces, so it is a tower from every turn of the camera
	for (const y of [52, 82]) {
		for (const x of [-56.5, 55]) for (const z of [-30, -6]) k.B('soot', x, y, z, 1.5, 14, 5);
		for (const x of [-34, -3, 28]) k.B('soot', x, y, -40.5, 6, 14, 1);
	}
	k.B('iron', -52, 129, -36, 2, 26, 2); k.B('banner', -50, 144, -35.5, 16, 10, 1);
	// ivy years deep
	for (const [x0, y0, z, n] of [[-49, 40, 7, 28], [49, 40, 25, 8], [31, 62, -23, 14], [-37, 44, -23, 18], [-59, 40, -18, 26], [18, 60, -42, 22]])
		for (let i = 0; i < n; i++) k.C('leaf', x0 + Math.sin(i * 0.8) * 4 + (rnd(i) - 0.5) * 4, y0 + i * 2.6, z + (i % 2), 5 + (i * 7) % 4, 4, 3);
	for (const [x, y, z, w] of [[-48, 112, -14, 14], [48, 52, 20, 12], [-48, 52, 20, 12]]) k.C('leaf', x, y, z, w, 5, 10);
});
// one tile deeper: what stands at the back moves back a tile, what runs from the back to the front grows by one
const deepen = cubes => cubes.map(([m, f, t, r]) => {
	const back = t[2] <= -21, runs = f[2] <= -23 && t[2] > -9;
	return [m, [f[0], f[1], f[2] - (back || runs ? 16 : 0)], [t[0], t[1], t[2] - (back ? 16 : 0)], r];
});
const watchTowerDeep = deepen(watchTower).concat(piece(k => {
	// the stretch of side wall this opens up: a merlon on the west and arrow slits both sides
	k.B('stone', -56, 112, -43, 9, 15, 11);
	for (const y of [52, 82]) for (const x of [-56.5, 55]) k.B('soot', x, y, -25, 1.5, 14, 5);
}));
// the siege tower's drawbridge, let down onto the hill: one tile, two wide running north-south (zero = walking surface)
const siegeBridge = piece(k => {
	k.B('plank', -8, -3, -8, 32, 3, 16); for (let z = -5; z < 8; z += 5) k.B('soot', -8, -0.5, z, 32, 1, 1);
	for (const x of [-10, 23]) { k.B('bark', x, -6, -8, 3, 6, 16); k.B('bark', x, 0, -1, 3, 9, 3); k.B('iron', x, 8, -8, 2, 1.5, 16); }
});
const fallSlice = band => piece(k => {
	// body down to the gully floor (the terrain hides what goes below ground)
	k.B('stone', -8, -56, -7, 16, 56, 30);
	k.B('stone', -8, -3, -8, 16, 3, 32);                                   // the walked face, once a wall
	if (band) {
		// a floor's string course, now standing upright
		k.B('stone', -4, -56, 23, 8, 56, 4); k.B('stone', -4, -0.5, -8, 8, 1, 32); for (const x of [-5, 4]) k.B('soot', x, -56, 23, 1, 56, 4.2);
		for (let i = 0; i < 12; i++) k.C('leaf', 6 + Math.sin(i) * 2, -2 - i * 2.6, 24, 4 + (i * 5) % 3, 4, 2);
	} else {
		for (const y of [-17, -39]) {                                          // arrow slits, lying down
			k.B('soot', -6, y, 23, 12, 6, 0.6); k.B('stone', -8, y - 1, 23, 2, 8, 2.5); k.B('stone', 6, y - 1, 23, 2, 8, 2.5);
		}
		k.B('moss', -6, -0.5, 8, 11, 1, 9);
	}
});
// a round turret broken off whole and lying across the ravine: one tile of it, two wide (zero = walking surface)
const turretSlice = seed => piece(k => {
	const rnd = rand(seed);
	k.B('stone', -7, -3, -8, 30, 3, 16); k.B('stone', -10, -9, -8, 36, 7, 16); k.B('stone', -11, -16, -8, 38, 8, 16); k.B('stone', -7, -22, -8, 30, 7, 16); k.B('stone', 0, -26, -8, 16, 5, 16);
	k.B('soot', -7 + Math.floor(rnd(1) * 18), -0.5, -6 + Math.floor(rnd(2) * 8), 8, 1, 6);
	k.C('soot', 27, -12, -1 + rnd(3) * 4, 1, 7, 4); k.B('stone', -12, -10, -8, 40, 2, 3);
	// what makes it a turret: its string course, arrow slits looking at the sky and the broken parapet along one side
	for (const x of [-9, 22]) { k.B('stone', x, -3, -8, 3, 5, 16); k.B('soot', x + (x < 0 ? 3 : -1), -0.5, -8, 1, 1, 16); }
	for (const z of [-7, 2]) k.B('stone', -12, 2, z, 5, 5, 5);
	k.B('soot', 14 + Math.floor(rnd(4) * 3), -0.5, -4, 3, 1, 9);
});
Object.assign(PIECES, {
	// the assault tower, four tiles wide and two deep (anchor: its second tile of the north row: x -24..40, z -8..24).
	// Zero = the ground of level 1; it stands on level 3 (y = 16), its floor is walked at level 6 (y = 40)
	c_siege_tower: piece(k => {
		for (const x0 of [-24, 24]) {
			for (const x of [x0, x0 + 12]) for (const z of [-7, 19]) k.B('bark', x, 16, z, 4, 98, 4);
			for (const y of [40, 66, 90]) { k.B('bark', x0, y, -7, 16, 3, 30); k.B('plank', x0 + 1, y + 3, -6, 14, 1, 28); }
			k.B('burlap', x0 + 2, 30, 20, 12, 34, 1.5); k.B('plank', x0 + 2, 69, 19, 12, 21, 2);
			k.C('soot', x0 + 8, 73, 21, 4, 12, 0.6);
			k.C('bark', x0 + 8, 38, 22, 2, 30, 1.5, [0, 0, 22.5]); k.C('bark', x0 + 8, 38, 22.5, 2, 30, 1.5, [0, 0, -22.5]);
			k.C('bark', x0 + 8, 13, 24, 20, 20, 3); k.C('bark', x0 + 8, 13, 24.3, 20, 20, 3, [0, 0, 45]); k.C('soot', x0 + 8, 18, 26, 10, 10, 1); k.C('iron', x0 + 8, 20.5, 26.5, 5, 5, 2);
		}
		for (let y = 16; y < 36; y += 9) k.B('bark', -8, y, 18, 32, 3, 3);
		k.B('plank', -8, 37, -8, 32, 3, 32);
		// the fighting top, high over the way through
		k.B('plank', -24, 92, 4, 64, 22, 14); k.B('bark', -26, 90, 3, 68, 3, 18); k.B('bark', -26, 113, 3, 68, 3, 18);
		for (const x of [-18, -6, 8, 20, 32]) k.C('soot', x, 98, 18, 4, 10, 0.6);
		for (let x = -26; x < 38; x += 12) k.B('plank', x, 116, 15, 7, 8, 4);
		k.B('burlap', -22, 117, 3, 60, 6, 10); k.B('burlap', -16, 123, 5, 48, 5, 6);
		for (const x of [-9, 23]) k.B('iron', x, 66, 1, 1.5, 26, 1.5);
		k.B('bark', 7, 128, 7, 2, 24, 2); k.B('banner', 9, 139, 7.5, 18, 12, 1);
		k.C('leaf', -20, 62, 21, 10, 5, 4); k.C('leaf', 34, 38, 22, 8, 6, 4);
	}),
	// the ramp up to it from behind: one tile, two wide (zero = walking surface)
	c_siege_ramp: piece(k => {
		k.B('plank', -8, -3, -8, 32, 3, 16); for (let z = -5; z < 8; z += 5) k.B('bark', -8, -0.5, z, 32, 1, 2);
		for (const x of [-10, 23]) { k.B('bark', x, -6, -8, 3, 8, 16); k.B('bark', x, -22, -2, 3, 16, 3); }
	}),
	// a catapult left where it broke: frame, wheels to the camera, the throwing arm snapped upward (2 x 2 tiles, anchor north-west)
	c_catapult: piece(k => {
		for (const z of [-3, 15]) k.B('bark', -7, 7, z, 30, 5, 4);
		for (const x of [-6, 18]) k.B('plank', x, 8, -3, 4, 4, 22);
		for (const x of [-3, 19]) { k.C('bark', x, 0, 21, 16, 16, 3); k.C('bark', x, 0, 21.3, 16, 16, 3, [0, 0, 45]); k.C('iron', x, 6, 23, 4, 4, 2); }
		for (const x of [2, 12]) k.B('bark', x, 8, 6, 4, 22, 4);
		k.B('bark', 1, 26, 6, 16, 4, 4);
		k.C('plank', 9, 8, 8, 4, 38, 4, [0, 0, -22.5]); k.C('bark', 18, 40, 8, 11, 6, 9, [0, 0, -22.5]); k.C('iron', 18, 45, 8, 7, 4, 6);
		k.C('burlap', -2, 8, 8, 10, 9, 10); k.C('stone', 26, 0, 4, 8, 7, 8, [0, 45, 0]); k.C('stone', -9, 0, -2, 6, 5, 6);
	}),
	// rock, roots and ivy standing proud of a cliff face (hung on the tile in front of it; zero = the ground it stands on)
	c_scarp_a: piece(k => {
		for (const [x, y, w, h, d] of [[-4, 0, 11, 14, 6], [4, 0, 8, 9, 8], [1, 12, 13, 12, 4], [-5, 22, 7, 10, 5], [4, 28, 9, 12, 3]]) k.C('stone', x, y, -8 + d / 2, w, h, d);
		k.C('moss', 1, 24, -4, 11, 2, 5); k.C('moss', -4, 14, -3, 8, 2, 5); k.C('leaf', 5, 38, -6, 7, 4, 5);
	}),
	c_scarp_b: piece(k => {
		for (const [x, tilt] of [[-5, 0], [0, 22.5], [5, -22.5]]) { k.C('bark', x, 6, -6.5, 2.5, 34, 2.5, [0, 0, tilt]); k.C('bark', x - tilt / 8, 0, -4, 3, 10, 5); }
		k.C('bark', 0, 24, -6, 15, 2, 2, [0, 0, 22.5]); k.C('leaf', -2, 36, -5, 10, 5, 6); k.C('stone', 4, 0, -4, 7, 6, 7, [0, 45, 0]);
	}),
	c_scarp_c: piece(k => {
		const rnd = rand(331);
		for (let i = 0; i < 20; i++) k.C('leaf', -5 + rnd(i) * 10, 40 - i * 1.7, -6.5 + (i % 2), 4 + (i * 5) % 4, 4, 2.5);
		k.C('stone', -3, 0, -5, 9, 10, 6); k.C('stone', 5, 0, -6, 6, 17, 4); k.C('moss', -3, 10, -5, 7, 2, 4);
	}),
	// the fallen tower: one tile of the shaft lying east-west, two tiles wide to the south (zero = walking surface)
	c_fall_a: fallSlice(false), c_fall_b: fallSlice(true),
	// the breach where it snapped: only the upper wall spans, and the gully path runs under it
	c_fall_arch: piece(k => {
		k.B('stone', -8, -10, -8, 16, 10, 32); k.B('bark', -8, -12, 18, 16, 3, 4); k.B('bark', -8, -12, -5, 16, 3, 4);
		k.B('stone', -6, -12, 24, 4, 3, 1); k.B('stone', 3, -11, 24, 4, 2, 1);
		k.B('soot', -2, -0.5, -3, 6, 1, 9);
	}),
	// the stump it broke from, four tiles by four on the west rise (anchor: x -24..40, z -24..40; walked ground at y = 40)
	c_fall_stump: raised(piece(k => {
		const rnd = rand(337);
		k.B('soot', -14, 38, -14, 44, 3, 44);
		for (let x = -24; x < 40; x += 8) { const h = 52 + Math.floor(rnd(x + 31) * 26) - (x > 8 ? 22 : 0); k.B('stone', x, 40, -24, 8, h, 11); if (rnd(x + 3) < 0.6) k.B('stone', x + 1, 40 + h, -23, 5, 5, 7); }
		for (let z = -13; z < 34; z += 8) k.B('stone', -24, 40, z, 11, 56 - (z + 13) * 0.8 + rnd(z + 40) * 14, 8);
		for (let x = -24; x < 38; x += 9) k.B('stone', x, 40, 31, 9, 8 + Math.floor(rnd(x + 77) * (x < -4 ? 26 : 9)), 9);
		k.B('stone', 32, 40, -13, 8, 24, 9); k.B('stone', 33, 40, -2, 6, 9, 7);
		for (const [x, y] of [[-12, 62], [8, 62], [-4, 90]]) { k.C('soot', x, y, -12.5, 8, 15, 1.5); k.C('stone', x, y + 15, -12, 12, 3, 3); }
		for (const [x, y] of [[-16, 48], [20, 46]]) k.C('soot', x, y, 40, 3, 11, 1);
		for (const x of [-18, 4, 22]) k.B('bark', x, 76, -13, 4, 4, 10 + rnd(x + 50) * 14);
		for (let i = 0; i < 26; i++) k.C('leaf', -22 + Math.sin(i * 0.8) * 4, 40 + i * 2.4, i < 12 ? 41 : -12, 5 + (i * 7) % 4, 4, 3);
	}), 16),
	// its crown, thrown clear and lying on its side, the blue roof pointing east (anchor: x -24..56, z -20..20; zero = ground)
	c_fall_crown: piece(k => {
		k.B('stone', -24, 0, -18, 32, 34, 36); k.B('soot', -25, 6, -11, 1.5, 22, 22);
		for (const x of [-22, -6]) { k.B('bark', x, 0, 18, 4, 34, 1.5); k.B('bark', x, 34, -18, 4, 1, 36); }
		for (const x of [-14, 0]) { k.B('soot', x, 12, 18, 4, 13, 1); k.B('stone', x - 2, 25, 18, 8, 3, 2); }
		for (const y of [0, 14, 28]) k.B('stone', 8, y, 12, 8, 7, 8);
		for (const z of [-18, -4]) k.B('stone', 8, 30, z, 8, 7, 8);
		[[12, 40], [22, 31], [32, 22], [42, 13], [50, 6]].forEach(([x, w]) => k.B('slate', x, 17 - w / 2 + 3, -w / 2, 10, w, w));
		k.B('iron', 60, 18, -1.5, 6, 3, 3); k.C('banner', 6, 34, 4, 14, 1.5, 22, [0, 22.5, 0]);
		for (const [x, z, s] of [[-28, 14, 8], [-30, -12, 6], [4, 24, 7], [20, 22, 5]]) k.C('stone', x, 0, z, s, s - 1, s, [0, 45, 0]);
		k.C('leaf', -14, 34, -8, 18, 4, 14);
	}),
	c_watch_green: watchTowerDeep,
	c_tower_ladder: piece(k => { for (const x of [-6, 4]) k.B('bark', x, 40, -8, 2, 70, 2); for (let y = 45; y < 106; y += 5) k.B('plank', -5, y, -8, 10, 1.5, 1.5); }),
	c_siege_bridge: siegeBridge,
	// its torn-off wheels, leaning at the low end and facing the camera (zero = the ground)
	c_siege_wheels: piece(k => {
		for (const [x, y, z, r] of [[-1, 0, 2, 0], [4, 0, -3, 22.5]]) { k.C('bark', x, y, z, 22, 22, 3, [0, 0, r]); k.C('bark', x, y, z + 0.3, 22, 22, 3, [0, 0, r + 45]); k.C('soot', x, y + 5, z + 2, 12, 12, 1); k.C('plank', x, y + 10, z + 2.5, 16, 2, 1); k.C('plank', x, y + 3, z + 2.5, 2, 16, 1); k.C('iron', x, y + 8, z + 3, 5, 5, 2); }
	}),
	c_turret_a: turretSlice(11), c_turret_b: turretSlice(12),
	// an abandoned ram under its torn hide roof, three tiles long running east-west (anchor: its west tile; zero = the ground)
	c_ram: piece(k => {
		k.C('bark', 16, 11, 0, 48, 10, 10); k.C('iron', 42, 10, 0, 8, 13, 13); k.C('iron', 8, 10.5, 0, 3, 11, 11);
		for (const x of [-3, 33]) for (const z of [-9, 9]) { k.C('bark', x, 0, z, 14, 14, 3); k.C('bark', x, 0, z + 0.3, 14, 14, 3, [0, 0, 45]); k.C('iron', x, 5, z + 2, 4, 4, 1.5); k.C('bark', x, 12, z, 3, 20, 3); }
		for (const side of [-1, 1]) k.C('plank', 15, 30, side * 6, 42, 2.5, 13, [side * 22.5, 0, 0]);
		k.C('burlap', 6, 33, 7, 17, 1.5, 11, [22.5, 0, 0]); k.C('burlap', 28, 32, 8, 9, 1.5, 10, [22.5, 0, 0]);
		k.C('bark', 15, 35, 0, 44, 3, 3); k.C('leaf', -4, 34, -4, 11, 4, 9);
	}),
	// a scaling ladder snapped and left against something to the north
	c_ladder_lean: piece(k => { for (const x of [-5, 3]) k.C('bark', x, 0, -2, 2, 26, 2, [-22.5, 0, 0]); for (let y = 4; y < 22; y += 5) k.C('plank', -1, y, 2 - y * 0.38, 10, 1.5, 2); k.C('bark', 4, 0, 6, 14, 2, 2, [0, 22.5, 0]); }),
	// shields, spears and a helm sunk in the grass
	c_wreck: piece(k => {
		k.C('banner', -3, 0, -1, 9, 2, 10, [0, 22.5, 0]); k.C('iron', -3, 2, -1, 3, 1, 3);
		k.C('water', 5, 1, 3, 7, 8, 2, [22.5, -22.5, 0]);
		for (const [x, z, r] of [[1, -5, 22.5], [6, -2, -22.5], [-6, 4, 45]]) { k.C('bark', x, 0, z, 1.5, 17, 1.5, [0, 0, r]); k.C('iron', x - Math.sin(r * 0.01745) * 9, 15, z, 2, 4, 2, [0, 0, r]); }
		k.C('iron', -5, 0, -5, 5, 4, 5); k.C('leaf', 3, 0, 6, 8, 2, 5);
	}),
	// an iron brazier still burning
	c_mc_cross: piece(k => {
		const oct = (m, y, r, h) => { k.C(m, 0, y, 0, r * 2, h, r * 0.83); k.C(m, 0, y, 0, r * 0.83, h, r * 2); k.C(m, 0, y, 0, r * 1.45, h, r * 1.45); };
		oct('stone', 0, 23, 3); oct('stone', 3, 21, 3);
		for (let i = 0; i < 8; i++) {
			const a = (i + 0.5) * Math.PI / 4, x = Math.cos(a) * 17, z = Math.sin(a) * 17;
			k.C('stone', x, 6, z, 4, 26, 4); k.C('soot', x, 6, z, 5, 2, 5); k.C('stone', x, 30, z, 5, 3, 5);
			const b = (i + 1) * Math.PI / 4, ax = Math.cos(b) * 17.5, az = Math.sin(b) * 17.5;
			k.C('stone', ax, 28, az, 6, 5, 6);
		}
		k.C('stone', 0, 6, 0, 6, 30, 6); k.C('soot', 0, 6, 0, 8, 3, 8);
		oct('stone', 33, 21, 4); oct('soot', 37, 22, 1); oct('stone', 38, 19, 4);
		for (let i = 0; i < 8; i++) { const a = (i + 0.5) * Math.PI / 4, x = Math.cos(a) * 19, z = Math.sin(a) * 19; k.C('stone', x, 38, z, 3, 12, 3); k.C('stone', x, 50, z, 2, 4, 2); }
		for (const [y, r] of [[42, 14], [48, 11], [54, 9], [60, 7], [66, 6], [72, 5], [78, 4], [84, 3], [90, 2.5], [96, 2]]) {
			oct('stone', y, r, 6);
			if (r > 3) for (const [x, z] of [[r, 0], [-r, 0], [0, r], [0, -r]]) k.C('stone', x, y + 3, z, 2, 2, 2);
		}
		k.C('stone', 0, 102, 0, 2, 16, 2); k.C('stone', 0, 111, 0, 9, 2, 2);
		k.C('moss', -14, 3, 12, 7, 1, 4); k.C('moss', 15, 0, -10, 6, 1, 5); k.C('moss', 6, 41, 12, 6, 1, 2); k.C('leaf', 14.5, 8, 7, 1, 18, 2);
		k.C('burlap', 8, 6, -6, 4, 4, 4); k.C('burlap', -7, 6, 8, 5, 5, 4); k.C('hay', -9, 6, -7, 4, 3, 4);
	}),
	c_brazier: piece(k => { for (const s of [-1, 1]) k.C('iron', s * 3, 0, 0, 1.5, 10, 1.5, [0, 0, s * 22.5]); k.C('iron', 0, 9, 0, 9, 4, 9); k.C('flame', 0, 13, 0, 7, 5, 7); k.C('hay', 0, 14, 0, 3, 7, 3, [0, 45, 0]); }),
});

const NAMES = Object.keys(PIECES);
// Darker than the paint ramps: at full strength the sun and the watercolor pass take these to near paper.
const TONE = { stripe: 0.72, stone: 0.68, rock: 0.68, strata: 0.74, banner: 0.7, slate: 0.72 };

// timber helpers shared with the Crag Watchpost's pieces (the fields rooms use them)
const cwPalisade = (k, x0, z0, along, len, y, gap) => {      // a plank parapet along x (along = 'x') or z, uneven tops, a gap [a, b) for a door
	for (let a = 0; a < len; a += 4) {
		if (gap && a >= gap[0] && a < gap[1]) continue;
		const h = 12 + ((a / 4) % 3 === 1 ? 4 : 0) + ((a / 4) % 5 === 2 ? -2 : 0);
		if (along === 'x') k.B('plank', x0 + a, y, z0, 3.5, h, 2); else k.B('plank', x0, y, z0 + a, 2, h, 3.5);
	}
	if (along === 'x') k.B('bark', x0, y + 6, z0 - 0.5, len, 2, 3); else k.B('bark', x0 - 0.5, y + 6, z0, 3, 2, len);
};
const cwSpike = (k, x, y, z, h) => { k.B('bark', x - 1.5, y, z - 1.5, 3, h, 3); k.B('bark', x - 1, y + h, z - 1, 2, 3, 2); k.B('iron', x - 0.5, y + h + 3, z - 0.5, 1, 3, 1); };
const cwThatch = (k, x0, z0, w, d, y, steps) => {            // a thatched gable roof, its ridge along x: fine courses of thatch over a
	const inset = (d / 2 + 3) / steps;                          // timber eave, plank gable ends, a dark ridge, crossed horns at the peaks
	k.B('bark', x0 - 3, y - 2, z0 - 4, w + 6, 2, d + 8);
	for (let i = 0; i < steps; i++) {
		const z = z0 - 3 + i * inset, len = d + 6 - 2 * i * inset;
		if (len <= 0) break;
		k.B('hay', x0 - 3, y + i * 3, z, w + 6, 3, len);
		if (i > 0) for (const gx of [x0 - 1, x0 + w - 1]) k.B('plank', gx, y + i * 3 - 3, z + 2, 2, 3, Math.max(1, len - 4));
	}
	const top = y + steps * 3;
	k.B('bark', x0 - 4, top - 1, z0 + d / 2 - 2, w + 8, 3, 4);
	for (const gx of [x0 - 3, x0 + w + 1]) for (const s of [-1, 1]) for (let i = 0; i < 4; i++) k.B('bark', gx, top + i * 2, z0 + d / 2 - 1 + s * (i * 1.6), 2, 2.5, 2);
	for (let i = 1; i < steps; i += 3) k.B('moss', x0 + (i * 11) % Math.max(1, w - 6), y + i * 3 + 3, z0 - 3 + i * inset, 6, 1, 3);
};
const cwBrace = (k, x0, y0, z0, dx, dz, rise) => {           // a diagonal brace of small timbers from (x0, y0, z0) to (x0 + dx, y0 + rise, z0 + dz)
	for (let i = 0; i <= 12; i++) k.B('bark', x0 + dx * i / 12 - 1.5, y0 + rise * i / 12, z0 + dz * i / 12 - 1.5, 3, rise / 12 + 1.5, 3);
};
// ---------------------------------------------------------------- The Hay Yard Fort (fields_3)
// the bandits' hay keep (zero = the rick mound's top at its middle tile; 3 x 3 tiles, x and z -24 .. 24; about 14 levels tall, y 112):
// a stone footing, a timber store with plank walls between posts and a barred door (south), a jettied hay loft over it, open between
// its posts and stuffed with bales, a hoist beam out to the south with a bale on the rope, a fighting gallery with a spiked parapet on
// brackets, a tall thatched roof with a lookout turret and banners; ricks heaped against the foot
PIECES.c_hy_keep = piece(k => {
	k.B('stone', -24, 0, -24, 48, 6, 48);
	for (let a = -22; a < 22; a += 9) for (const [x, z] of [[a, -24.5], [a, 22.5], [-24.5, a], [22.5, a]]) k.B('rock', x, 0, z, 5, 3, 2);
	k.B('plank', -21, 6, -21, 42, 34, 42);
	for (const x of [-22, -8, 6, 19]) for (const z of [-22, 19]) k.B('bark', x, 6, z, 3, 34, 3);
	for (const z of [-8, 6]) for (const x of [-22, 19]) k.B('bark', x, 6, z, 3, 34, 3);
	for (const y of [20, 37]) k.B('bark', -22, y, -22, 44, 3, 44);
	k.B('soot', -6, 6, 20.6, 12, 18, 1); for (let x = -5; x <= 3; x += 4) k.B('iron', x, 6, 21, 1.5, 18, 1); k.B('bark', -8, 24, 20.5, 16, 3, 2);
	for (const [x, z] of [[-14, -21.6], [10, -21.6], [-14, 20.6], [10, 20.6]]) k.B('soot', x, 26, z, 5, 7, 1);
	for (const [x, z] of [[-21.6, -4], [20.6, -4]]) k.B('soot', x, 26, z, 1, 7, 5);
	// the jettied hay loft
	k.B('bark', -28, 40, -28, 56, 4, 56);
	for (let a = -26; a <= 22; a += 8) for (const [x, z] of [[a, -28], [a, 26], [-28, a], [26, a]]) cwBrace(k, x + 1, 30, z + 1, 0, 0, 10);
	for (const x of [-28, -10, 8, 25]) for (const z of [-28, 25]) k.B('bark', x, 44, z, 3, 28, 3);
	for (const z of [-10, 8]) for (const x of [-28, 25]) k.B('bark', x, 44, z, 3, 28, 3);
	for (let x = -25; x < 24; x += 8) for (let z = -25; z < 24; z += 8) for (let y = 44; y < 66; y += 6) {
		if ((x * 7 + z * 3 + y) % 5 === 0) continue;
		k.B('hay', x + ((y + z) % 3) - 1, y, z + ((x + y) % 3) - 1, 7.5, 6, 7.5);
	}
	for (const y of [56]) k.B('bark', -28, y, -28, 56, 2, 56);
	k.B('bark', -28, 70, -28, 56, 4, 56);
	// the hoist beam to the south, the rope and a bale
	k.B('bark', -2, 64, 20, 4, 4, 22); k.B('bark', -1.5, 60, 38, 3, 4, 3);
	k.B('burlap', -0.5, 34, 39, 1, 30, 1); k.B('hay', -5, 26, 35, 10, 8, 9); k.B('iron', -2, 33, 38, 4, 1, 4);
	// the fighting gallery
	k.B('plank', -32, 74, -32, 64, 3, 64);
	for (let a = -30; a <= 26; a += 8) for (const [x, z] of [[a, -32], [a, 30], [-32, a], [30, a]]) cwBrace(k, x + 1, 64, z + 1, 0, 0, 10);
	cwPalisade(k, -32, -32, 'x', 64, 77, null); cwPalisade(k, -32, 30, 'x', 64, 77, [28, 36]);
	cwPalisade(k, -32, -32, 'z', 64, 77, null); cwPalisade(k, 30, -32, 'z', 64, 77, null);
	for (const x of [-31, 31]) for (const z of [-31, 31]) cwSpike(k, x, 77, z, 22);
	// the roof and the lookout turret
	for (const x of [-26, 23]) for (const z of [-26, 23]) k.B('bark', x, 77, z, 3, 18, 3);
	cwThatch(k, -30, -30, 60, 60, 95, 9);
	k.B('plank', -7, 104, -7, 14, 14, 14); for (const x of [-8, 6]) for (const z of [-8, 6]) k.B('bark', x, 104, z, 2, 16, 2);
	cwThatch(k, -9, -9, 18, 18, 120, 4);
	k.B('bark', -0.5, 126, -0.5, 1, 14, 1); k.B('banner', 0.5, 132, -0.5, 8, 6, 1);
	k.B('banner', 32.5, 50, -4, 1, 18, 8); k.B('banner', -4, 50, 32.5, 8, 18, 1); k.B('banner', -33.5, 50, -4, 1, 18, 8);
	// ricks heaped against the foot
	for (const [x, z, w] of [[26, -18, 9], [26, 10, 10], [10, 26, 9]]) {
		k.B('hay', x, 0, z, w, 8, w); k.B('hay', x + 1.5, 8, z + 1.5, w - 3, 5, w - 3); k.B('hay', x + 3, 13, z + 3, w - 6, 3, w - 6);
	}
});

// the hay keep's roof after the fire (fields_3; zero = the walls' top at the middle tile, x tile 11, z tile 5; over 13 x 7 tiles,
// x -104 .. 104, z -56 .. 56). The north slope keeps its old brown thatch, sagging and holed near the ridge, its dormers and fringe; the
// south slope, over the breach, burnt away to its frame: charred rafters from the ridge to the wall plate, some snapped short, two broken
// purlins across them, rags of thatch caught on them; the ridge beam cracked in the middle and sagging; smoke still rising
PIECES.c_up3_hk_roof = piece(k => {
	const N = 17, H = 3.5, HW = 112, HD = 64, TOP = N * H;
	const hole = (x, i) => i > N - 6 && Math.abs(Math.sin(x * 0.29 + i * 1.7)) > 0.62;
	for (let i = 0; i < N; i++) {                                                    // the north slope's thatch, to the ridge
		const hd = HD * (1 - i / N), hw = HW - i * 3.4, y = i * H, mat = i % 4 === 3 ? 'hay' : 'burlap';
		if (hd < 2) break;
		for (let x = -hw; x < hw; x += 16) {
			const w = Math.min(16, hw - x);
			if (!hole(x, i)) k.B(i > N - 4 ? 'soot' : mat, x, y, -hd, w, H, hd - 2);
		}
		if (i % 5 === 2) for (let x = -hw + 10; x < hw - 10; x += 37) k.B('moss', x + (i * 13) % 20, y + H - 0.5, -hd + 1, 9, 1, 4);
	}
	for (let x = -HW + 2; x < HW - 2; x += 4) k.B('hay', x, -3 - (x * 7 & 3), -HD - 1, 3.5, 3 + (x * 7 & 3), 3);   // the fringe
	k.B('soot', -HW + 4, 0, -3, HW * 2 - 8, 3, 3);                                    // the thatch's burnt edge along the ridge line
	for (const x of [-56, 0, 56]) {                                                // dormers on the north slope
		const z = -44, y = 12;
		k.B('plank', x - 9, y, z - 6, 18, 14, 14); k.B('soot', x - 5, y + 3, z - 6.6, 10, 8, 1); k.B('bark', x - 9, y, z - 7, 18, 2, 1.5);
		for (let j = 0; j < 4; j++) k.B('burlap', x - 11 + j * 2.5, y + 14 + j * 3, z - 8, 22 - j * 5, 3, 18 - j);
	}
	const slope = t => [TOP - 2 - t * (TOP - 2), t * HD];                          // a rafter's line, ridge (t 0) to wall plate (t 1)
	for (let x = -HW + 12, n = 0; x <= HW - 12; x += 25, n++) {                    // the south slope's rafters, charred, some snapped
		const reach = [1, 0.5, 1, 0.75, 1, 0.4, 1, 1, 0.6][n % 9];
		const [y, z] = slope(reach / 2), L = Math.hypot(TOP - 2, HD) * reach, ang = Math.atan2(TOP - 2, HD) * 180 / Math.PI;
		k.C('char', x, y - 5, z, 5, 6, L, [ang, 0, 0]);                                 // one straight beam along the slope
		if (reach < 1) { const [y, z] = slope(1); k.B('char', x - 2.5, y, z - 12, 5, 5, 11); }   // its foot still on the wall plate
	}
	{ const [y, z] = slope(0.55);                                                    // a purlin, broken through
		for (const [a, b] of [[-HW + 12, -30], [6, 60]]) k.B('char', a, y + 1, z - 3, b - a, 5, 5); }
	k.B('char', -HW + 4, 0, HD - 4, HW * 2 - 8, 3, 4);                               // the wall plate
	for (let x = -HW + 14; x < HW - 14; x += 8) {                                  // the ridge beam, cracked and sagging in the middle
		const sag = Math.max(0, 14 - Math.abs(x) / 4);
		if (Math.abs(x) > 3) k.B('char', x, TOP - 3 - sag, -3, 8, 4, 6);
	}
	for (const [x, t, w] of [[-70, 0.2, 14], [24, 0.5, 18], [80, 0.15, 10], [-20, 0.8, 12]]) {   // rags of thatch on the frame
		const [y, z] = slope(t); k.B('burlap', x, y + 1, z - 4, w, 2.5, 8); k.B('soot', x + 2, y + 3, z - 3, w - 4, 1, 5);
	}
	k.C('soot', -30, TOP - 6, 20, 16, 5, 12); k.C('soot', -26, TOP + 2, 18, 10, 6, 9); k.C('soot', -22, TOP + 10, 16, 6, 6, 6);   // smoke
});
// the burnt top of a timber wall (zero = the wall's top; one tile): charred post stubs of uneven height, a snapped rail hanging from one,
// a slanted broken beam, embers of soot on the top
PIECES.c_hk_stubs = piece(k => {
	k.B('soot', -8, -1, -8, 16, 1.5, 16);
	[[-7, -7, 18], [5, -7, 9], [-7, 5, 12], [5, 5, 24]].forEach(([x, z, h], i) => { k.B('char', x, 0, z, 2.5, h, 2.5); k.B('char', x + 0.5, h, z + 0.5, 1.5, 2, 1.5); });
	for (let i = 0; i < 5; i++) k.B('char', -5 + i * 2.2, 14 - i * 2.4, -7, 2.5, 2.5, 2.5);
	k.B('char', -6, 4, 0, 13, 2.5, 2.5); k.B('burlap', 1, 0, -3, 5, 1.5, 4);
});
// charred joists at a floor's burnt edge (zero = the floor's walk; along x, sticking out south, +z): broken beams of uneven length,
// a few loose boards, soot on the edge
PIECES.c_hk_joists = piece(k => {
	[9, 4, 12, 6].forEach((len, i) => { const x = -7 + i * 4; k.B('char', x, -4, 6, 2.5, 4, len); k.B('char', x + 0.5, -6, 6 + len - 2, 1.5, 2, 2); });
	k.B('soot', -8, -1, 7, 16, 1, 1); k.B('plank', -6, -0.5, 8, 6, 1, 3); k.B('char', 2, -1.5, 10, 5, 1, 2);
});
// one tile of the hay keep's timber storey, its north face, jettied (zero = the storey's floor walk; the face stands 3.5 out at z -11.5;
// six levels tall, y 0 .. 48): a soffit and two curved brackets under the sill, corner posts, sill, middle and top rails, a curved brace,
// pale daub panels between
PIECES.c_hk_frame = piece(k => {
	k.B('plank', -8, -2, -11.5, 16, 2, 3.5); k.B('bark', -8, -3.5, -11.8, 16, 1.5, 1.5);
	for (const x of [-7, 5]) for (let i = 0; i < 4; i++) k.B('bark', x, -4 - i * 3, -11 + i * 0.8, 2, 3, 2);
	k.B('bark', -8, 0, -11, 16, 48, 2.5);
	for (const x of [-8, 6]) k.B('bark', x, 0, -12.5, 2, 48, 1.6);
	for (const y of [0, 23, 46]) k.B('bark', -8, y, -12.6, 16, 2, 1.7);
	for (const [y0, y1] of [[2, 23], [25, 46]]) k.B('plaster', -6, y0, -11.8, 12, y1 - y0, 0.9);
	for (let i = 0; i < 7; i++) k.B('bark', -6 + i * 1.7, 3 + i * 2.9, -12.4, 2, 3, 1.4);
	for (let i = 0; i < 7; i++) k.B('bark', 4 - i * 1.7, 26 + i * 2.9, -12.4, 2, 3, 1.4);
});
// one tile of the hay keep's stone, its north face (zero = the walk of the yard, level 3; the face at z -8; `h` texels tall): coursed
// rubble of uneven stones standing a little proud, a battered plinth at the foot (ground faces only), a string course at the top, a slit
const hkStone = (h, plinth, slit, corbels) => piece(k => {
	let row = 0;
	for (let y = 0; y < h - 3; row++) {
		const rh = 5 + (row * 3) % 4;
		for (let x = -8 + ((row * 5) % 6); x < 8;) {
			const w = 5 + ((row * 7 + Math.round(x) * 3) & 3) * 1.5, ww = Math.min(w, 8 - x);
			if (ww > 0.5) k.B('stone', x, y, -8.4 - ((row + Math.round(x)) % 3) * 0.4, ww - 0.6, rh - 0.6, 1.4);
			x += w;
		}
		y += rh;
	}
	if (plinth) { k.B('stone', -8, 0, -10.5, 16, 5, 2.6); k.B('stone', -8, 5, -9.6, 16, 3, 1.7); k.B('moss', -6, 0, -10.8, 7, 2, 1); }
	k.B('stone', -8, h - 3, -10, 16, 3, 2.2);
	if (slit) { k.B('soot', -1, h * 0.45, -9.6, 2, 11, 1.6); k.B('stone', -2.5, h * 0.45 + 11, -9.8, 5, 2, 1.8); }
	if (corbels) for (const x of [-6, 2]) { k.B('stone', x, h - 8, -10.5, 4, 3, 2.5); k.B('stone', x + 0.5, h - 11, -9.8, 3, 3, 1.8); }
});
PIECES.c_hk_stone = hkStone(56, true, false, false);
PIECES.c_hk_stoneslit = hkStone(56, true, true, false);
PIECES.c_hk_tower = hkStone(64, false, true, true);
PIECES.c_hk_inner = hkStone(48, false, false, false);
// the bandits' standard (zero = the ground or walk; one tile): a tall pole, a long tattered banner, a cross-bar, iron tip
PIECES.c_hk_banner = piece(k => {
	k.B('bark', -1, 0, -1, 2, 52, 2); k.B('bark', -1, 48, -7, 2, 2, 14); k.B('iron', -0.5, 52, -0.5, 1, 4, 1);
	k.B('banner', -0.5, 26, -6, 1, 22, 12); k.B('banner', -0.5, 22, -6, 1, 4, 5); k.B('banner', -0.5, 22, 2, 1, 4, 4);
});

// ---------------------------------------------------------------- the toll gate (fields_1, The Holloway)
// coursed stone faces of 1..7 levels (zero = the foot of the face; the north face of a tile): the gate's masonry fitted to every wall
for (let n = 1; n <= 7; n++) PIECES['c_tg_face' + n] = hkStone(n * 8, false, false, false);
for (let n = 5; n <= 7; n++) PIECES['c_tg_slit' + n] = hkStone(n * 8, false, true, false);
// the portcullis (zero = the lane floor at the gate's north mouth, the middle of three tiles): a rounded stone arch round the 3 x 3 tile
// passage, the iron grate half raised in it, its spiked teeth hanging over the lane, chains up to the winch slots
PIECES.c_tg_portcullis = piece(k => {
	for (const x of [-26, 22]) k.B('stone', x, 0, -11, 4, 22, 4);                    // the jambs
	for (let i = 0; i <= 8; i++) {                                                  // the arch's voussoirs
		const a = Math.PI * i / 8, x = -24 * Math.cos(a), y = 16 + 10 * Math.sin(a);
		k.C('stone', x, y, -9, 5, 5, 5.5);
	}
	k.B('stone', -28, 27, -11.5, 56, 3, 4);
	for (let x = -21; x <= 21; x += 6) { k.B('iron', x - 1, 10, -8.5, 2, 16, 2); k.B('iron', x - 0.5, 7, -8.3, 1, 3, 1.4); }   // bars, teeth
	for (const y of [12, 18, 24]) k.B('iron', -22, y, -8.8, 44, 1.6, 1.4);
	for (const x of [-16, 16]) for (let y = 26; y < 40; y += 3) k.B('iron', x - 0.5, y, -8.6, 1, 2.2, 1);  // chains to the slots
});
// a turret's slate cap (zero = the turret top at tile (4, 7); covers tiles x 3..4, z 5..10): a steep hipped roof with an overhang, a
// lead ridge, a finial and a pennant; the east turret is the same turned round at (18, 8)
PIECES.c_tg_cap = piece(k => {
	const cx = -8, cz = 8, N = 12, H = 4;
	for (let i = 0; i < N; i++) {
		const hw = 19 - i * 1.35, hd = 51 - i * 1.35;
		if (hw < 2) break;
		k.B(i % 3 === 2 ? 'stone' : 'slate', cx - hw, i * H, cz - hd, hw * 2, H, hd * 2);
		if (i === 0) k.B('stone', cx - hw - 1, -2, cz - hd - 1, hw * 2 + 2, 2, hd * 2 + 2);
	}
	k.B('iron', cx - 1.5, N * H, cz - 36, 3, 2, 72);                                  // the lead ridge
	for (const dz of [-36, 36]) { k.B('iron', cx - 0.5, N * H, cz + dz - 0.5, 1, 12, 1); k.B('banner', cx, N * H + 7, cz + dz, 0.6, 4, 7); }
	for (const dz of [-24, 0, 24]) { k.B('stone', cx - 20, 14, cz + dz - 4, 4, 9, 8); k.B('slate', cx - 22, 22, cz + dz - 5, 6, 3, 10); k.B('soot', cx - 20.6, 16, cz + dz - 2, 1, 5, 4); }   // dormer loops, west
});
// the fallen gallery (zero = the yard floor, the hall's south foot at the middle tile x 11, z 12; seven tiles wide): the timber gallery
// that ran along the hall's open south side, fallen in two lengths: snapped posts still standing, decks leaning from the hall floor
// (7 levels up) down into the yard, broken rails, planks and a rope; the middle three tiles left clear over the gate passage
PIECES.c_tg_fall = piece(k => {
	const T = 56, top = 30, run = 40, tilt = Math.atan2(top, run) * 180 / Math.PI, L = Math.hypot(top, run);
	for (const [x0, w] of [[-56, 36], [22, 34]]) {
		k.C('plank', x0 + w / 2, top / 2 - 1.5, -6 + run / 2, w, 3, L, [tilt, 0, 0]);   // the deck, fallen on a snapped post, its foot in the yard
		for (let x = x0 + 3; x < x0 + w; x += 11) k.C('bark', x, top / 2 - 4, -6 + run / 2, 3, 3, L - 2, [tilt, 0, 0]);
		k.B('char', x0 + w / 2 - 2, 0, -6, 4, top, 4);                                    // the post it rests on
		for (let x = x0 + 2; x < x0 + w - 4; x += 12) k.B('char', x, 0, -9, 3, 12 + ((x * 7) & 15), 3);   // snapped posts by the wall
		k.C('bark', x0 + w / 2, 1.5, run + 2, w * 0.8, 3, 3, [0, 18, 0]);              // a rail thrown down, planks
		k.B('plank', x0 + 4, 0, run - 6, 10, 1.5, 5); k.B('plank', x0 + w - 14, 0, run + 4, 12, 1.5, 4); k.B('plank', x0 + 9, 0, 6, 8, 1.5, 9);
	}
	k.B('bark', -60, T - 1, -9, 120, 3, 3);                                         // the hall's edge beam, the stubs of the joists
	for (let x = -56; x < 56; x += 10) k.B('char', x, T - 3, -7, 3, 3, 4 + ((x * 5) & 3));
	for (const x of [-44, 30]) for (let y = 34; y < T; y += 3) k.B('iron', x, y, -7.5, 1, 2, 1);   // a chain still hanging from the beam
});
// the chain across the north lane (zero = the lane floor, middle of three tiles): two iron-shod posts, a sagging chain between them,
// the toll board nailed to a third post, a lantern
PIECES.c_tg_chain = piece(k => {
	for (const x of [-22, 20]) { k.B('bark', x, 0, -1, 3, 18, 3); k.B('iron', x - 0.5, 15, -1.5, 4, 2, 4); }
	for (let i = 0; i <= 10; i++) { const t = i / 10, x = -20 + 40 * t, y = 15 - 7 * Math.sin(Math.PI * t); k.B('iron', x, y, -0.5, 3.5, 1.5, 1.5); }
	k.B('bark', 26, 0, -1, 2.5, 22, 2.5); k.B('plank', 21, 13, -2.5, 13, 9, 1.5); for (const y of [15, 18]) k.B('soot', 23, y, -3.2, 9, 1, 0.8);
	k.B('iron', -24, 18, -1, 1, 4, 1); k.B('flame', -25, 13, -1.5, 3, 3, 3); k.B('iron', -26, 12, -2, 5, 1, 4);
});

// ---------------------------------------------------------------- the tourney ground (fields_2, The Tilted Meadow)
// timber scaffold faces of 1..7 levels (zero = the foot; the north face of a tile): a plank riser for one level, posts, rails and
// cross braces over a plank skin for more; the grandstand's and the side stands' bare sides
for (let n = 1; n <= 7; n++) PIECES['c_tn_brace' + n] = piece(k => {
	const h = n * 8;
	k.B('plank', -8, 0, -8.6, 16, h, 1);
	if (n === 1) { k.B('bark', -8, h - 1.5, -9.4, 16, 1.5, 1); return; }
	for (const x of [-8, 6]) k.B('bark', x, 0, -10, 2, h, 2);
	for (let y = 0; y + 8 <= h; y += 16) {
		k.B('bark', -8, y + 7, -9.8, 16, 1.5, 1.4);
		const L = Math.hypot(12, Math.min(16, h - y)), a = Math.atan2(Math.min(16, h - y), 12) * 180 / Math.PI;
		k.C('bark', 0, y + Math.min(16, h - y) / 2 - 0.75, -9.5, L, 1.5, 1, [0, 0, a]);
		k.C('bark', 0, y + Math.min(16, h - y) / 2 - 0.75, -9.7, L, 1.5, 1, [0, 0, -a]);
	}
});
// the cloth hung from a gallery's edge (zero = the deck; the north face of a tile): a balustrade of posts and a rail on the deck,
// striped cloth hanging below it, a painted shield in the middle
PIECES.c_tn_valance = piece(k => {
	for (const x of [-8, 6]) k.B('bark', x, 0, -8.5, 2, 9, 2); k.B('bark', -8, 8, -9, 16, 2, 2.5);
	for (let i = 0; i < 4; i++) k.B(i % 2 ? 'canvas' : 'banner', -8 + i * 4, -18 + (i % 2) * 2, -9.6, 4, 18 - (i % 2) * 2, 1);
	k.B('bark', -8, -1.5, -10, 16, 1.5, 1.5);
	k.B('iron', -4, -13, -10.6, 8, 9, 1); k.B('banner', -3, -12, -11, 6, 7, 0.6); k.B('canvas', -0.75, -12, -11.3, 1.5, 7, 0.5);
	k.B('iron', -3, -6, -10.6, 6, 2, 1);
});
// the gallery roof over a tile's depth of two (zero = the roof's foot at the front post top; tile z 1, reaching back over z 0):
// a plank lean-to rising to the back screen, a scalloped striped valance along its front, a post down to the deck
PIECES.c_tn_roof = piece(k => {
	const tilt = Math.atan2(6, 32) * 180 / Math.PI;
	k.C('plank', 0, 2, -8, 17, 2, 33, [-tilt, 0, 0]);
	for (let i = 0; i < 4; i++) k.B(i % 2 ? 'canvas' : 'banner', -8 + i * 4, -6 + (i % 2) * 2, 7.4, 4, 6 - (i % 2) * 2, 1);
	k.B('bark', -1, -32, 6, 2.5, 32, 2.5);
	k.B('bark', -8.5, -1, 6.5, 17, 2, 2);
});
// the royal box's canopy (zero = the top of its posts at tile x 11, z 3; over x 8..14, z 0..5): a striped pavilion roof in courses
// rising to a ridge, a scalloped valance round its eaves, a gable over the front with the lord's arms, a spire and pennants
PIECES.c_tn_box = piece(k => {
	const cz = -8, HW = 58, HD = 50, N = 9, H = 4;
	for (let i = 0; i < N; i++) {
		const hw = HW - i * 4.5, hd = HD - i * 5.2;
		for (let x = -hw, j = 0; x < hw; x += 8, j++) k.B(j % 2 ? 'canvas' : 'banner', x, i * H, cz - hd, Math.min(8, hw - x), H, hd * 2);
	}
	for (let x = -HW, j = 0; x < HW; x += 8, j++) {                                    // the valance, front and back
		for (const z of [cz - HD - 1, cz + HD]) k.B(j % 2 ? 'banner' : 'canvas', x, -7 + (j % 2) * 2, z, 8, 7 - (j % 2) * 2, 1);
	}
	for (let z = cz - HD, j = 0; z < cz + HD; z += 8, j++) for (const x of [-HW - 1, HW]) k.B(j % 2 ? 'banner' : 'canvas', x, -7 + (j % 2) * 2, z, 1, 7 - (j % 2) * 2, 8);
	k.B('bark', -HW, -1.5, cz - HD, HW * 2, 1.5, HD * 2);
	for (let i = 0; i < 6; i++) k.B('plank', -20 + i * 3.5, i * 4, cz + HD - 2, 40 - i * 7, 4, 3);    // the front gable
	k.B('iron', -7, 6, cz + HD + 1, 14, 14, 1.2); k.B('banner', -6, 7, cz + HD + 1.6, 12, 12, 0.6); k.B('flame', -1, 9, cz + HD + 2, 2, 8, 0.6);
	k.B('bark', -1.5, N * H, cz - 1.5, 3, 22, 3); k.B('iron', -1, N * H + 22, cz - 1, 2, 4, 2);                       // the spire
	k.B('banner', 1.5, N * H + 12, cz - 0.5, 14, 8, 1); k.B('banner', 15, N * H + 14, cz - 0.5, 6, 4, 1);
	for (const [x, z] of [[-HW, cz - HD], [HW, cz - HD], [-HW, cz + HD], [HW, cz + HD]]) { k.B('bark', x - 1, 0, z - 1, 2, 18, 2); k.B('banner', x, 10, z - 0.5, 7, 6, 1); }
});
PIECES.c_tn_box_torn = piece(k => {
	const burnt = x => x > -6;   // the east half burnt away to its frame
	const cz = -8, HW = 58, HD = 50, N = 9, H = 4;
	for (let i = 0; i < N; i++) {
		const hw = HW - i * 4.5, hd = HD - i * 5.2;
		for (let x = -hw, j = 0; x < hw; x += 8, j++) {
			if (!burnt(x) || (i === 0 && j % 3 === 0)) k.B(j % 2 ? 'canvas' : 'banner', x, i * H, cz - hd, Math.min(8, hw - x), H, hd * 2);
		}
	}
	for (let x = -HW, j = 0; x < HW; x += 8, j++) {                                    // the valance, front and back
		for (const z of [cz - HD - 1, cz + HD]) if (!burnt(x) || j % 3 === 1) k.B(j % 2 ? 'banner' : 'canvas', x, -7 + (j % 2) * 2, z, 8, 7 - (j % 2) * 2, 1);
	}
	for (let z = cz - HD, j = 0; z < cz + HD; z += 8, j++) for (const x of [-HW - 1, HW]) k.B(j % 2 ? 'banner' : 'canvas', x, -7 + (j % 2) * 2, z, 1, 7 - (j % 2) * 2, 8);
	k.B('bark', -HW, -1.5, cz - HD, HW * 2, 1.5, HD * 2);
	for (let i = 0; i < 6; i++) k.B('plank', -20 + i * 3.5, i * 4, cz + HD - 2, 40 - i * 7, 4, 3);    // the front gable
	k.B('iron', -7, 6, cz + HD + 1, 14, 14, 1.2); k.B('banner', -6, 7, cz + HD + 1.6, 12, 12, 0.6); k.B('flame', -1, 9, cz + HD + 2, 2, 8, 0.6);
	k.B('bark', -1.5, N * H, cz - 1.5, 3, 22, 3); k.B('iron', -1, N * H + 22, cz - 1, 2, 4, 2);                       // the spire
	k.B('banner', 1.5, N * H + 14, cz - 0.5, 8, 6, 1);
	for (const [x, z] of [[-HW, cz - HD], [HW, cz - HD], [-HW, cz + HD], [HW, cz + HD]]) { k.B('bark', x - 1, 0, z - 1, 2, 18, 2); k.B('banner', x, 10, z - 0.5, 7, 6, 1); }
	const ang = Math.atan2(N * H, HD) * 180 / Math.PI, L = Math.hypot(N * H, HD);    // charred rafters, eave to ridge, some snapped
	for (let x = -4, j = 0; x < HW; x += 10, j++) for (const sgn of [-1, 1]) {
		const l = L * (j % 3 === 1 ? 0.55 : 1);
		k.C('char', x, N * H / 2 * (l / L) - 1.25, cz + sgn * (HD - HD / 2 * (l / L)), 2.5, 2.5, l, [sgn * ang, 0, 0]);
	}
	k.C('char', HW / 2 - 4, N * H - 2, cz, HW, 2.5, 2.5, [0, 0, -6]);                      // the ridge beam, sagging
});
// a row of seats on a stand (zero = the row's top; one tile, facing south): plank boards on the top, a bench board along the front,
// its legs
PIECES.c_tn_seat = piece(k => {
	for (let x = -8; x < 8; x += 4) k.B('plank', x + 0.2, -0.6, -8, 3.6, 0.8, 16);
	k.B('plank', -8, 3, 2, 16, 1.5, 5); k.B('bark', -8, 2, 6.5, 16, 1, 1);
	for (const x of [-7, 5]) k.B('bark', x, 0, 3, 2, 3, 2);
});
// the ruin (the tournament ended in fire): burnt seats, the torn valance, the torn canopy, a fallen pavilion
PIECES.c_tn_seat_burnt = piece(k => {
	for (let x = -8, i = 0; x < 8; x += 4, i++) if (i !== 2) k.B(i % 2 ? 'char' : 'soot', x + 0.2, -0.6, -8 + (i * 5) % 6, 3.6, 0.8, 16 - (i * 5) % 6);
	k.B('char', -8, 2.4, 2, 9, 1.5, 5); k.C('char', 4, 1, 4, 8, 1.5, 4, [0, 0, -20]);
	k.B('char', -7, 0, 3, 2, 2.5, 2); k.B('soot', -5, -0.4, -4, 6, 0.6, 5);
});
PIECES.c_tn_valance_torn = piece(k => {
	k.B('bark', -8, 0, -8.5, 2, 9, 2); k.B('bark', -8, 8, -9, 9, 2, 2.5); k.C('bark', 4, 6, -9, 8, 2, 2, [0, 0, -25]);
	[[0, 'banner', 14], [1, 'canvas', 6], [2, 'banner', 9], [3, 'canvas', 3]].forEach(([i, m, l]) => k.B(m, -8 + i * 4, -l, -9.6, 4, l, 1));
	k.B('soot', -8, -3, -9.8, 16, 1.5, 0.6);
});
// a fallen pavilion (zero = the ground, middle of 3 x 3 tiles): the pole snapped, the striped cloth collapsed in a heap over the
// stumps of its walls, a guy rope trailing, the pennant in the dirt
PIECES.c_tn_pavilion_down = piece(k => {
	for (let i = 0; i < 10; i++) { const a = i * 0.63, r = 6 + (i * 7) % 12; k.C(i % 2 ? 'canvas' : 'banner', Math.cos(a) * r, 0, Math.sin(a) * r, 14, 3 + (i % 3) * 2, 10, [0, i * 37, (i % 2 ? 8 : -6)]); }
	k.C('banner', 0, 4, 0, 18, 6, 16, [0, 20, 0]); k.C('canvas', -2, 9, 1, 10, 4, 9, [0, 50, 0]);
	k.B('bark', -1, 0, -1, 2, 14, 2); k.C('bark', 10, 3, 8, 2, 2, 26, [0, 40, -10]);
	for (const [x, z] of [[-18, -6], [16, -10], [-8, 18]]) k.B('canvas', x, 0, z, 5, 5 + ((x * 3) & 3), 2);
	k.B('banner', 18, 0.2, 14, 10, 0.6, 4);
});
// the tilt (zero = the yard; one tile along x): the barrier the knights ride either side of, posts and two rails boarded in red and
// white, a cap rail
PIECES.c_tn_tilt = piece(k => {
	k.B('bark', -1.5, 0, -1.5, 3, 12, 3);
	for (let i = 0; i < 4; i++) k.B(i % 2 ? 'canvas' : 'banner', -8 + i * 4, 1, -1, 4, 8, 2);
	k.B('plank', -8, 9, -2, 16, 2, 4); k.B('bark', -8, 4, -1.4, 16, 1.2, 2.8);
});
// a tournament pavilion (zero = the ground, middle of 3 x 3 tiles): a round striped tent, its walls, a cone roof, a scalloped valance,
// the door flaps tied back, the centre pole and a long pennant
PIECES.c_tn_pavilion = piece(k => {
	const R = 21, seg = 16;
	for (let i = 0; i < seg; i++) {
		const a = i / seg * Math.PI * 2, x = Math.cos(a) * R, z = Math.sin(a) * R;
		if (!(i >= 3 && i <= 5)) k.C(i % 2 ? 'canvas' : 'banner', x, 0, z, 9, 18, 2, [0, -a * 180 / Math.PI + 90, 0]);
		k.C(i % 2 ? 'banner' : 'canvas', x * 1.08, 13, z * 1.08, 9, 6, 1.5, [0, -a * 180 / Math.PI + 90, 0]);   // the valance
	}
	for (let i = 0; i < 14; i++) {                                                 // the cone: thin courses, each an octagon
		const r = R + 2 - i * 1.6, mat = Math.floor(i / 2) % 2 ? 'canvas' : 'banner';
		if (r < 1) break;
		for (const rot of [0, 22.5, 45, 67.5]) k.C(mat, 0, 18 + i * 2.2, 0, r * 2 * 0.92, 2.2, r * 2 * 0.38, [0, rot, 0]);
		for (const rot of [0, 22.5, 45, 67.5]) k.C(mat, 0, 18 + i * 2.2, 0, r * 2 * 0.38, 2.2, r * 2 * 0.92, [0, rot, 0]);
	}
	k.B('bark', -1, 0, -1, 2, 56, 2); k.B('banner', 1, 44, -0.5, 16, 5, 1); k.B('banner', 17, 45, -0.5, 6, 3, 1);
	for (const x of [-6, 6]) k.B('canvas', x - 1, 0, 19, 3, 16, 2);
});

// ---------------------------------------------------------------- the siege belfry (fields_5)
// the belfry's side, 1..7 levels (zero = the run's foot; the north face of a tile): a plank skin under raw hides nailed on in
// overlapping rows against fire arrows, battens across, the posts of its frame at the edges
for (let n = 1; n <= 7; n++) PIECES['c_sb_hide' + n] = piece(k => {
	const h = n * 8;
	k.B('plank', -8, 0, -8.6, 16, h, 1);
	for (let y = 0, i = 0; y < h; y += 7, i++) k.B(i % 4 === 2 ? 'soot' : 'burlap', -8 + (i % 2) * 3, y, -9.6, 13 - (i % 2), Math.min(8, h - y), 1);
	for (const x of [-8, 6]) k.B('bark', x, 0, -10.2, 2, h, 2);
	for (let y = 6; y < h; y += 16) k.B('bark', -8, y, -10.4, 16, 1.5, 1.2);
	for (let y = 3; y < h; y += 8) k.B('iron', -1, y, -10.4, 1, 1, 0.8);
});
// the belfry's roof (zero = level ROOF + 1 over tile 11, 9; over x 9..13, z 7..11): a steep hide roof on rafters, a ridge, the
// open front gable toward the wall with a hoarding of planks, a banner pole
PIECES.c_sb_roof = piece(k => {
	pitched(k, 'soot', 0, -6, 0, 84, 84, 34, true, 'plank');
	for (let x = -36; x <= 36; x += 18) for (const sg of [-1, 1]) k.C('burlap', x, 6, sg * 22, 10, 3, 26, [sg * -38, 0, 0]);   // hides laid over it
	for (let x = -40; x <= 40; x += 16) k.B('bark', x - 1, -8, -42, 2, 4, 84);
	k.B('bark', -42, -8, -42, 84, 3, 3); k.B('bark', -42, -8, 40, 84, 3, 3);
	k.B('bark', -1, 28, -6, 2, 30, 2); k.B('banner', 1, 44, -5.5, 16, 10, 1); k.B('banner', 17, 46, -5.5, 6, 5, 1);
});
// the drawbridge (zero = the wall walk; tile 11, 6, three tiles wide): planks on two beams, a rail of cleats, the chains running
// back up to the belfry's frame
PIECES.c_sb_bridge = piece(k => {
	for (let x = -24; x < 24; x += 4) k.B('plank', x + 0.2, -1.5, -8, 3.6, 1.5, 16);
	for (const x of [-22, 18]) k.B('bark', x, -4, -8, 4, 3, 16);
	for (let z = -6; z < 8; z += 4) k.B('bark', -24, 0, z, 48, 0.8, 1);
	for (const x of [-22, 21]) k.C('iron', x, 0, 6, 1.2, 1.2, 34, [-52, 0, 0]);
});
// a belfry wheel (zero = the moat's floor, against the tile's west edge): a great solid wheel of planks with an iron tyre and a hub,
// half sunk in the water
PIECES.c_sb_wheel = piece(k => {
	const R = 18, Y = 12;
	for (let i = 0; i < 6; i++) k.C(i % 2 ? 'plank' : 'bark', -3, Y - R, 0, 4, R * 2, 11, [i * 30, 0, 0]);
	for (let i = 0; i < 16; i++) { const a = i / 16 * Math.PI * 2; k.C('iron', -4.5, Y + Math.sin(a) * R - 1.25, Math.cos(a) * R, 2.5, 2.5, 8, [-i * 22.5, 0, 0]); }
	k.C('iron', 0, Y - 3, 0, 6, 6, 6); k.C('bark', -6, Y - 2, 0, 8, 4, 4);
});
// the trebuchet (zero = the ground at tile 18, 14; over x 16..20, z 13..16): a sledge of beams, two A-frames, the axle, the long arm
// cocked down at the back with its sling laid in the trough, the counterweight box of stones up high, a winch
PIECES.c_sb_trebuchet = piece(k => {
	const zc = 8, AX = 62;
	for (const x of [-30, 26]) k.B('bark', x, 0, zc - 30, 4, 5, 60);
	for (const z of [zc - 30, zc - 2, zc + 26]) k.B('bark', -30, 5, z, 60, 4, 4);
	for (const x of [-16, 12]) {
		k.C('bark', x + 2, 0, zc - 12, 4, AX + 8, 4, [-17, 0, 0]); k.C('bark', x + 2, 0, zc + 12, 4, AX + 8, 4, [17, 0, 0]);
		k.B('bark', x, 26, zc - 14, 4, 3, 28);
	}
	k.C('iron', 0, AX - 2, zc, 34, 4, 4);
	const ang = Math.atan2(52, 44) * 180 / Math.PI;                                           // the arm through the axle: long end down south
	k.C('bark', 0, 49 - 3.5, zc + 11, 7, 7, 102, [ang, 0, 0]); k.C('iron', 0, 49 - 4, zc + 11, 8, 1, 30, [ang, 0, 0]);
	for (const x of [-5, 4]) k.B('bark', x, 74, zc - 23, 2, 16, 2);                             // the counterweight box hung from its short end
	k.C('plank', 0, 56, zc - 22, 24, 20, 22); k.C('stone', 0, 76, zc - 22, 18, 4, 16); k.C('iron', 0, 66, zc - 22, 26, 2, 24);
	k.B('plank', -6, 5, zc + 26, 12, 3, 22); k.C('burlap', 0, 8, zc + 34, 8, 4, 10);            // the trough and the sling
	k.C('stone', 0, 8, zc + 44, 9, 8, 9);
	k.C('bark', -26, 10, zc + 20, 4, 14, 4); k.C('bark', 22, 10, zc + 20, 4, 14, 4); k.C('bark', -2, 20, zc + 20, 52, 4, 4);
});
// a mantlet (zero = the ground, one tile, facing north): a wheeled screen of planks the archers sheltered behind, a prop at the back,
// arrows stuck in it
PIECES.c_sb_mantlet = piece(k => {
	k.C('plank', 0, 2, -2, 15, 18, 2.5, [-10, 0, 0]); for (const x of [-6, 0, 6]) k.C('bark', x, 2, -3.5, 2, 18, 1, [-10, 0, 0]);
	k.C('bark', 0, 0, 4, 2, 16, 2, [28, 0, 0]);
	for (const x of [-7, 7]) k.C('plank', x, 0, -1, 2, 6, 6);
	for (const [x, y] of [[-3, 12], [4, 9], [1, 15]]) k.C('bark', x, y, -5, 0.8, 0.8, 7, [-20, 0, 0]);
});
// fascines in the moat (zero = the water, one tile): bundles of brushwood thrown in to fill it, half sunk, tied with withies
PIECES.c_sb_fascine = piece(k => {
	for (const [x, z, r] of [[-3, -3, 20], [3, 2, -35], [-2, 5, 70], [4, -5, 5]]) {
		k.C('bark', x, -2, z, 16, 4, 4, [0, r, 0]);
		k.C('hay', x, -1, z, 15, 3, 3, [0, r, 0]);
	}
});

// >>> hay keep floors (generated by tools/scenes/field_rooms.py hk_js; do not edit)
PIECES.c_up1_hk_loft = piece(k => {
	k.B('plank', -72, -2, -72, 16, 2, 16);
	k.B('bark', -72, -1.6, -64, 16, 1.8, 1.5);
	k.B('plank', -72, -2, -56, 16, 2, 16);
	k.B('bark', -72, -1.6, -48, 16, 1.8, 1.5);
	k.B('plank', -72, -2, -40, 16, 2, 16);
	k.B('bark', -72, -1.6, -32, 16, 1.8, 1.5);
	k.B('plank', -72, -2, -24, 16, 2, 16);
	k.B('bark', -72, -1.6, -16, 16, 1.8, 1.5);
	k.B('plank', -72, -2, -8, 16, 2, 16);
	k.B('bark', -72, -1.6, 0, 16, 1.8, 1.5);
	k.B('plank', -72, -2, 8, 16, 2, 16);
	k.B('bark', -72, -1.6, 16, 16, 1.8, 1.5);
	k.B('plank', -72, -2, 24, 16, 2, 16);
	k.B('bark', -72, -1.6, 32, 16, 1.8, 1.5);
	k.B('plank', -72, -2, 40, 16, 2, 16);
	k.B('bark', -72, -1.6, 48, 16, 1.8, 1.5);
	k.B('char', -67, -4, 54, 2.5, 4, 4);
	k.B('char', -63, -4, 54, 2.5, 4, 12);
	k.B('char', -59, -4, 54, 2.5, 4, 6);
	k.B('soot', -72, -1.2, 52, 16, 1.4, 3);
	k.B('plank', -56, -2, -72, 16, 2, 16);
	k.B('bark', -56, -1.6, -72, 16, 1.8, 1.5);
	k.B('plank', -56, -2, -56, 16, 2, 16);
	k.B('bark', -56, -1.6, -56, 16, 1.8, 1.5);
	k.B('plank', -56, -2, -40, 16, 2, 16);
	k.B('bark', -56, -1.6, -40, 16, 1.8, 1.5);
	k.B('plank', -56, -2, -24, 16, 2, 16);
	k.B('bark', -56, -1.6, -24, 16, 1.8, 1.5);
	k.B('plank', -56, -2, -8, 16, 2, 16);
	k.B('bark', -56, -1.6, -8, 16, 1.8, 1.5);
	k.B('plank', -56, -2, 8, 16, 2, 16);
	k.B('bark', -56, -1.6, 8, 16, 1.8, 1.5);
	k.B('plank', -56, -2, 24, 16, 2, 16);
	k.B('bark', -56, -1.6, 24, 16, 1.8, 1.5);
	k.B('plank', -56, -2, 40, 16, 2, 16);
	k.B('bark', -56, -1.6, 40, 16, 1.8, 1.5);
	k.B('char', -55, -4, 54, 2.5, 4, 9);
	k.B('char', -47, -4, 54, 2.5, 4, 12);
	k.B('char', -43, -4, 54, 2.5, 4, 6);
	k.B('soot', -56, -1.2, 52, 16, 1.4, 3);
	k.B('plank', -40, -2, -72, 16, 2, 16);
	k.B('bark', -40, -1.6, -64, 16, 1.8, 1.5);
	k.B('plank', -40, -2, -56, 16, 2, 16);
	k.B('bark', -40, -1.6, -48, 16, 1.8, 1.5);
	k.B('plank', -40, -2, -40, 16, 2, 16);
	k.B('bark', -40, -1.6, -32, 16, 1.8, 1.5);
	k.B('plank', -40, -2, -24, 16, 2, 16);
	k.B('bark', -40, -1.6, -16, 16, 1.8, 1.5);
	k.B('char', -39, -4, -10, 2.5, 4, 9);
	k.B('char', -35, -4, -10, 2.5, 4, 4);
	k.B('char', -27, -4, -10, 2.5, 4, 6);
	k.B('soot', -40, -1.2, -12, 16, 1.4, 3);
	k.B('plank', -24, -2, -72, 16, 2, 16);
	k.B('bark', -24, -1.6, -72, 16, 1.8, 1.5);
	k.B('plank', -24, -2, -56, 16, 2, 16);
	k.B('bark', -24, -1.6, -56, 16, 1.8, 1.5);
	k.B('plank', -24, -2, -40, 16, 2, 16);
	k.B('bark', -24, -1.6, -40, 16, 1.8, 1.5);
	k.B('plank', -24, -2, -24, 16, 2, 16);
	k.B('bark', -24, -1.6, -24, 16, 1.8, 1.5);
	k.B('plank', -24, -2, -8, 16, 2, 16);
	k.B('bark', -24, -1.6, -8, 16, 1.8, 1.5);
	k.B('plank', -24, -2, 8, 16, 2, 16);
	k.B('bark', -24, -1.6, 8, 16, 1.8, 1.5);
	k.B('plank', -24, -2, 24, 16, 2, 16);
	k.B('bark', -24, -1.6, 24, 16, 1.8, 1.5);
	k.B('plank', -24, -2, 40, 16, 2, 16);
	k.B('bark', -24, -1.6, 40, 16, 1.8, 1.5);
	k.B('char', -23, -4, 54, 2.5, 4, 9);
	k.B('char', -19, -4, 54, 2.5, 4, 4);
	k.B('char', -15, -4, 54, 2.5, 4, 12);
	k.B('soot', -24, -1.2, 52, 16, 1.4, 3);
	k.B('plank', -8, -2, -72, 16, 2, 16);
	k.B('bark', -8, -1.6, -64, 16, 1.8, 1.5);
	k.B('plank', -8, -2, -56, 16, 2, 16);
	k.B('bark', -8, -1.6, -48, 16, 1.8, 1.5);
	k.B('plank', -8, -2, -40, 16, 2, 16);
	k.B('bark', -8, -1.6, -32, 16, 1.8, 1.5);
	k.B('plank', -8, -2, -24, 16, 2, 16);
	k.B('bark', -8, -1.6, -16, 16, 1.8, 1.5);
	k.B('plank', -8, -2, -8, 16, 2, 16);
	k.B('bark', -8, -1.6, 0, 16, 1.8, 1.5);
	k.B('plank', -8, -2, 8, 16, 2, 16);
	k.B('bark', -8, -1.6, 16, 16, 1.8, 1.5);
	k.B('plank', -8, -2, 24, 16, 2, 16);
	k.B('bark', -8, -1.6, 32, 16, 1.8, 1.5);
	k.B('char', -3, -4, 38, 2.5, 4, 4);
	k.B('char', 1, -4, 38, 2.5, 4, 12);
	k.B('char', 5, -4, 38, 2.5, 4, 6);
	k.B('soot', -8, -1.2, 36, 16, 1.4, 3);
	k.B('plank', 8, -2, -72, 16, 2, 16);
	k.B('bark', 8, -1.6, -72, 16, 1.8, 1.5);
	k.B('plank', 8, -2, -56, 16, 2, 16);
	k.B('bark', 8, -1.6, -56, 16, 1.8, 1.5);
	k.B('plank', 8, -2, -40, 16, 2, 16);
	k.B('bark', 8, -1.6, -40, 16, 1.8, 1.5);
	k.B('plank', 8, -2, -24, 16, 2, 16);
	k.B('bark', 8, -1.6, -24, 16, 1.8, 1.5);
	k.B('plank', 8, -2, -8, 16, 2, 16);
	k.B('bark', 8, -1.6, -8, 16, 1.8, 1.5);
	k.B('plank', 8, -2, 8, 16, 2, 16);
	k.B('bark', 8, -1.6, 8, 16, 1.8, 1.5);
	k.B('plank', 8, -2, 24, 16, 2, 16);
	k.B('bark', 8, -1.6, 24, 16, 1.8, 1.5);
	k.B('plank', 8, -2, 40, 16, 2, 16);
	k.B('bark', 8, -1.6, 40, 16, 1.8, 1.5);
	k.B('char', 9, -4, 54, 2.5, 4, 9);
	k.B('char', 17, -4, 54, 2.5, 4, 12);
	k.B('char', 21, -4, 54, 2.5, 4, 6);
	k.B('soot', 8, -1.2, 52, 16, 1.4, 3);
	k.B('plank', 24, -2, -72, 16, 2, 16);
	k.B('bark', 24, -1.6, -64, 16, 1.8, 1.5);
	k.B('plank', 24, -2, -56, 16, 2, 16);
	k.B('bark', 24, -1.6, -48, 16, 1.8, 1.5);
	k.B('plank', 24, -2, -40, 16, 2, 16);
	k.B('bark', 24, -1.6, -32, 16, 1.8, 1.5);
	k.B('plank', 24, -2, -24, 16, 2, 16);
	k.B('bark', 24, -1.6, -16, 16, 1.8, 1.5);
	k.B('plank', 24, -2, -8, 16, 2, 16);
	k.B('bark', 24, -1.6, 0, 16, 1.8, 1.5);
	k.B('plank', 24, -2, 8, 16, 2, 16);
	k.B('bark', 24, -1.6, 16, 16, 1.8, 1.5);
	k.B('plank', 24, -2, 24, 16, 2, 16);
	k.B('bark', 24, -1.6, 32, 16, 1.8, 1.5);
	k.B('plank', 24, -2, 40, 16, 2, 16);
	k.B('bark', 24, -1.6, 48, 16, 1.8, 1.5);
	k.B('char', 25, -4, 54, 2.5, 4, 9);
	k.B('char', 29, -4, 54, 2.5, 4, 4);
	k.B('char', 37, -4, 54, 2.5, 4, 6);
	k.B('soot', 24, -1.2, 52, 16, 1.4, 3);
	k.B('plank', 40, -2, -72, 16, 2, 16);
	k.B('bark', 40, -1.6, -72, 16, 1.8, 1.5);
	k.B('plank', 40, -2, -56, 16, 2, 16);
	k.B('bark', 40, -1.6, -56, 16, 1.8, 1.5);
	k.B('plank', 40, -2, -40, 16, 2, 16);
	k.B('bark', 40, -1.6, -40, 16, 1.8, 1.5);
	k.B('plank', 40, -2, -24, 16, 2, 16);
	k.B('bark', 40, -1.6, -24, 16, 1.8, 1.5);
	k.B('plank', 40, -2, -8, 16, 2, 16);
	k.B('bark', 40, -1.6, -8, 16, 1.8, 1.5);
	k.B('plank', 40, -2, 8, 16, 2, 16);
	k.B('bark', 40, -1.6, 8, 16, 1.8, 1.5);
	k.B('plank', 40, -2, 24, 16, 2, 16);
	k.B('bark', 40, -1.6, 24, 16, 1.8, 1.5);
	k.B('plank', 40, -2, 40, 16, 2, 16);
	k.B('bark', 40, -1.6, 40, 16, 1.8, 1.5);
	k.B('char', 41, -4, 54, 2.5, 4, 9);
	k.B('char', 45, -4, 54, 2.5, 4, 4);
	k.B('char', 49, -4, 54, 2.5, 4, 12);
	k.B('soot', 40, -1.2, 52, 16, 1.4, 3);
	k.B('plank', 56, -2, -72, 16, 2, 16);
	k.B('bark', 56, -1.6, -64, 16, 1.8, 1.5);
	k.B('plank', 56, -2, -56, 16, 2, 16);
	k.B('bark', 56, -1.6, -48, 16, 1.8, 1.5);
	k.B('plank', 56, -2, -40, 16, 2, 16);
	k.B('bark', 56, -1.6, -32, 16, 1.8, 1.5);
	k.B('plank', 56, -2, -24, 16, 2, 16);
	k.B('bark', 56, -1.6, -16, 16, 1.8, 1.5);
	k.B('plank', 56, -2, -8, 16, 2, 16);
	k.B('bark', 56, -1.6, 0, 16, 1.8, 1.5);
	k.B('plank', 56, -2, 8, 16, 2, 16);
	k.B('bark', 56, -1.6, 16, 16, 1.8, 1.5);
	k.B('plank', 56, -2, 24, 16, 2, 16);
	k.B('bark', 56, -1.6, 32, 16, 1.8, 1.5);
	k.B('plank', 56, -2, 40, 16, 2, 16);
	k.B('bark', 56, -1.6, 48, 16, 1.8, 1.5);
	k.B('char', 61, -4, 54, 2.5, 4, 4);
	k.B('char', 65, -4, 54, 2.5, 4, 12);
	k.B('char', 69, -4, 54, 2.5, 4, 6);
	k.B('soot', 56, -1.2, 52, 16, 1.4, 3);
	k.B('hay', -70, 0, -54, 13, 9, 13); k.B('hay', -69, 9, -53, 10, 5, 10); k.B('hay', -67, 14, -51, 6, 4, 6); k.B('bark', -64, 18, -48, 1, 3, 1);
	k.B('hay', 57, 0, -70, 13, 9, 13); k.B('hay', 59, 9, -69, 10, 5, 10); k.B('hay', 61, 14, -67, 6, 4, 6); k.B('bark', 63, 18, -64, 1, 3, 1);
	k.B('hay', -6, 0, -38, 13, 9, 13); k.B('hay', -5, 9, -37, 10, 5, 10); k.B('hay', -3, 14, -35, 6, 4, 6); k.B('bark', 0, 18, -32, 1, 3, 1);
	k.B('hay', -54, 0, 9, 13, 9, 13); k.B('hay', -53, 9, 11, 10, 5, 10); k.B('hay', -51, 14, 13, 6, 4, 6); k.B('bark', -48, 18, 15, 1, 3, 1);
	k.B('iron', 61, 0, 13, 6, 7, 6); k.C('flame', 64, 7, 16, 4, 4, 4); k.C('soot', 64, 0, 16, 10, 0.6, 10);
	k.B('iron', -67, 0, -19, 6, 7, 6); k.C('flame', -64, 7, -16, 4, 4, 4); k.C('soot', -64, 0, -16, 10, 0.6, 10);
	k.B('plank', 24, -2, -40, 16, 42, 16); k.B('bark', 24, 39, -26, 16, 1.5, 2);
	k.B('plank', 24, -2, -24, 16, 34, 16); k.B('bark', 24, 31, -10, 16, 1.5, 2);
	k.B('plank', 24, -2, -8, 16, 26, 16); k.B('bark', 24, 23, 6, 16, 1.5, 2);
	k.B('plank', 24, -2, 8, 16, 18, 16); k.B('bark', 24, 15, 22, 16, 1.5, 2);
	k.B('plank', 24, -2, 24, 16, 10, 16); k.B('bark', 24, 7, 38, 16, 1.5, 2);
});
PIECES.c_up2_hk_upper = piece(k => {
	k.B('plank', -72, -2, -72, 16, 2, 16);
	k.B('bark', -72, -1.6, -64, 16, 1.8, 1.5);
	k.B('plank', -72, -2, -56, 16, 2, 16);
	k.B('bark', -72, -1.6, -48, 16, 1.8, 1.5);
	k.B('plank', -72, -2, -40, 16, 2, 16);
	k.B('bark', -72, -1.6, -32, 16, 1.8, 1.5);
	k.B('plank', -72, -2, -24, 16, 2, 16);
	k.B('bark', -72, -1.6, -16, 16, 1.8, 1.5);
	k.B('char', -67, -4, -10, 2.5, 4, 4);
	k.B('char', -63, -4, -10, 2.5, 4, 12);
	k.B('char', -59, -4, -10, 2.5, 4, 6);
	k.B('soot', -72, -1.2, -12, 16, 1.4, 3);
	k.B('plank', -56, -2, -72, 16, 2, 16);
	k.B('bark', -56, -1.6, -72, 16, 1.8, 1.5);
	k.B('plank', -56, -2, -56, 16, 2, 16);
	k.B('bark', -56, -1.6, -56, 16, 1.8, 1.5);
	k.B('plank', -56, -2, -40, 16, 2, 16);
	k.B('bark', -56, -1.6, -40, 16, 1.8, 1.5);
	k.B('plank', -56, -2, -24, 16, 2, 16);
	k.B('bark', -56, -1.6, -24, 16, 1.8, 1.5);
	k.B('plank', -56, -2, -8, 16, 2, 16);
	k.B('bark', -56, -1.6, -8, 16, 1.8, 1.5);
	k.B('char', -55, -4, 6, 2.5, 4, 9);
	k.B('char', -47, -4, 6, 2.5, 4, 12);
	k.B('char', -43, -4, 6, 2.5, 4, 6);
	k.B('soot', -56, -1.2, 4, 16, 1.4, 3);
	k.B('plank', -40, -2, -72, 16, 2, 16);
	k.B('bark', -40, -1.6, -64, 16, 1.8, 1.5);
	k.B('plank', -40, -2, -56, 16, 2, 16);
	k.B('bark', -40, -1.6, -48, 16, 1.8, 1.5);
	k.B('plank', -40, -2, -40, 16, 2, 16);
	k.B('bark', -40, -1.6, -32, 16, 1.8, 1.5);
	k.B('plank', -40, -2, -24, 16, 2, 16);
	k.B('bark', -40, -1.6, -16, 16, 1.8, 1.5);
	k.B('char', -39, -4, -10, 2.5, 4, 9);
	k.B('char', -35, -4, -10, 2.5, 4, 4);
	k.B('char', -27, -4, -10, 2.5, 4, 6);
	k.B('soot', -40, -1.2, -12, 16, 1.4, 3);
	k.B('plank', -24, -2, -72, 16, 2, 16);
	k.B('bark', -24, -1.6, -72, 16, 1.8, 1.5);
	k.B('plank', -24, -2, -56, 16, 2, 16);
	k.B('bark', -24, -1.6, -56, 16, 1.8, 1.5);
	k.B('plank', -24, -2, -40, 16, 2, 16);
	k.B('bark', -24, -1.6, -40, 16, 1.8, 1.5);
	k.B('plank', -24, -2, -24, 16, 2, 16);
	k.B('bark', -24, -1.6, -24, 16, 1.8, 1.5);
	k.B('plank', -24, -2, -8, 16, 2, 16);
	k.B('bark', -24, -1.6, -8, 16, 1.8, 1.5);
	k.B('char', -23, -4, 6, 2.5, 4, 9);
	k.B('char', -19, -4, 6, 2.5, 4, 4);
	k.B('char', -15, -4, 6, 2.5, 4, 12);
	k.B('soot', -24, -1.2, 4, 16, 1.4, 3);
	k.B('plank', -8, -2, -72, 16, 2, 16);
	k.B('bark', -8, -1.6, -64, 16, 1.8, 1.5);
	k.B('plank', -8, -2, -56, 16, 2, 16);
	k.B('bark', -8, -1.6, -48, 16, 1.8, 1.5);
	k.B('plank', -8, -2, -40, 16, 2, 16);
	k.B('bark', -8, -1.6, -32, 16, 1.8, 1.5);
	k.B('plank', -8, -2, -24, 16, 2, 16);
	k.B('bark', -8, -1.6, -16, 16, 1.8, 1.5);
	k.B('plank', -8, -2, -8, 16, 2, 16);
	k.B('bark', -8, -1.6, 0, 16, 1.8, 1.5);
	k.B('char', -3, -4, 6, 2.5, 4, 4);
	k.B('char', 1, -4, 6, 2.5, 4, 12);
	k.B('char', 5, -4, 6, 2.5, 4, 6);
	k.B('soot', -8, -1.2, 4, 16, 1.4, 3);
	k.B('plank', 8, -2, -72, 16, 2, 16);
	k.B('bark', 8, -1.6, -72, 16, 1.8, 1.5);
	k.B('plank', 8, -2, -56, 16, 2, 16);
	k.B('bark', 8, -1.6, -56, 16, 1.8, 1.5);
	k.B('plank', 8, -2, -40, 16, 2, 16);
	k.B('bark', 8, -1.6, -40, 16, 1.8, 1.5);
	k.B('plank', 8, -2, -24, 16, 2, 16);
	k.B('bark', 8, -1.6, -24, 16, 1.8, 1.5);
	k.B('plank', 8, -2, -8, 16, 2, 16);
	k.B('bark', 8, -1.6, -8, 16, 1.8, 1.5);
	k.B('char', 9, -4, 6, 2.5, 4, 9);
	k.B('char', 17, -4, 6, 2.5, 4, 12);
	k.B('char', 21, -4, 6, 2.5, 4, 6);
	k.B('soot', 8, -1.2, 4, 16, 1.4, 3);
	k.B('plank', 24, -2, -72, 16, 2, 16);
	k.B('bark', 24, -1.6, -64, 16, 1.8, 1.5);
	k.B('plank', 24, -2, -56, 16, 2, 16);
	k.B('bark', 24, -1.6, -48, 16, 1.8, 1.5);
	k.B('char', 25, -4, -42, 2.5, 4, 9);
	k.B('char', 29, -4, -42, 2.5, 4, 4);
	k.B('char', 37, -4, -42, 2.5, 4, 6);
	k.B('soot', 24, -1.2, -44, 16, 1.4, 3);
	k.B('plank', 40, -2, -72, 16, 2, 16);
	k.B('bark', 40, -1.6, -72, 16, 1.8, 1.5);
	k.B('plank', 40, -2, -56, 16, 2, 16);
	k.B('bark', 40, -1.6, -56, 16, 1.8, 1.5);
	k.B('plank', 40, -2, -40, 16, 2, 16);
	k.B('bark', 40, -1.6, -40, 16, 1.8, 1.5);
	k.B('plank', 40, -2, -24, 16, 2, 16);
	k.B('bark', 40, -1.6, -24, 16, 1.8, 1.5);
	k.B('char', 41, -4, -10, 2.5, 4, 9);
	k.B('char', 45, -4, -10, 2.5, 4, 4);
	k.B('char', 49, -4, -10, 2.5, 4, 12);
	k.B('soot', 40, -1.2, -12, 16, 1.4, 3);
	k.B('plank', 56, -2, -72, 16, 2, 16);
	k.B('bark', 56, -1.6, -64, 16, 1.8, 1.5);
	k.B('plank', 56, -2, -56, 16, 2, 16);
	k.B('bark', 56, -1.6, -48, 16, 1.8, 1.5);
	k.B('plank', 56, -2, -40, 16, 2, 16);
	k.B('bark', 56, -1.6, -32, 16, 1.8, 1.5);
	k.B('plank', 56, -2, -24, 16, 2, 16);
	k.B('bark', 56, -1.6, -16, 16, 1.8, 1.5);
	k.B('plank', 56, -2, -8, 16, 2, 16);
	k.B('bark', 56, -1.6, 0, 16, 1.8, 1.5);
	k.B('char', 61, -4, 6, 2.5, 4, 4);
	k.B('char', 65, -4, 6, 2.5, 4, 12);
	k.B('char', 69, -4, 6, 2.5, 4, 6);
	k.B('soot', 56, -1.2, 4, 16, 1.4, 3);
	k.B('hay', -54, 0, -70, 13, 9, 13); k.B('hay', -53, 9, -69, 10, 5, 10); k.B('hay', -51, 14, -67, 6, 4, 6); k.B('bark', -48, 18, -64, 1, 3, 1);
	k.B('hay', 41, 0, -54, 13, 9, 13); k.B('hay', 43, 9, -53, 10, 5, 10); k.B('hay', 45, 14, -51, 6, 4, 6); k.B('bark', 47, 18, -48, 1, 3, 1);
	k.B('hay', -22, 0, -54, 13, 9, 13); k.B('hay', -21, 9, -53, 10, 5, 10); k.B('hay', -19, 14, -51, 6, 4, 6); k.B('bark', -16, 18, -48, 1, 3, 1);
	k.B('iron', 13, 0, -67, 6, 7, 6); k.C('flame', 16, 7, -64, 4, 4, 4); k.C('soot', 16, 0, -64, 10, 0.6, 10);
});
// ---------------------------------------------------------------- the ruined abbey (fields_4)
// a church wall face of 5..7 levels with a tall pointed window (zero = the run's foot; the north face of a tile): coursed stone, the
// lancet's dark opening with a stone mullion and a pointed head stepped in, a hood mould over it, ivy creeping up one side
for (let n = 5; n <= 7; n++) PIECES['c_ab_win' + n] = piece(k => {
	const h = n * 8, y0 = 10, wh = h - 22;
	for (const [x, w] of [[-8, 4], [4, 4]]) {
		for (let y = 0, row = 0; y < h - 3; row++) { const rh = 5 + (row * 3) % 4; k.B('stone', x, y, -8.4 - (row % 3) * 0.4, w - 0.4, Math.min(rh, h - 3 - y) - 0.6, 1.4); y += rh; }
	}
	k.B('stone', -4, 0, -8.6, 8, y0, 1.4);
	k.B('soot', -4, y0, -8.2, 8, wh, 0.8);
	k.B('stone', -0.75, y0, -9.2, 1.5, wh - 3, 1.2);
	for (let i = 0; i < 4; i++) { k.B('stone', -4, y0 + wh - 4 + i * 1.5, -8.8, 1.2 + i, 1.5, 1.2); k.B('stone', 2.8 - i, y0 + wh - 4 + i * 1.5, -8.8, 1.2 + i, 1.5, 1.2); }
	k.B('stone', -4, y0 + wh + 2, -8.6, 8, h - 3 - (y0 + wh + 2), 1.4);
	k.B('stone', -5, y0 + wh + 1, -10, 10, 1.5, 1.6); k.B('stone', -5.5, y0 + wh - 8, -10, 1.5, 9, 1.6); k.B('stone', 4, y0 + wh - 8, -10, 1.5, 9, 1.6);
	k.B('stone', -8, h - 3, -10, 16, 3, 2.2);
	k.B('ivy', 4.5, 0, -10.2, 3.5, h * 0.7, 0.2);
});
// the vault rib still standing across the nave (zero = the nave floor at the middle of the span, the middle of the west tile; spans z -24..24,
// two tiles wide in x): two springer piers, a pointed arch of voussoirs carrying the walk, cracked through on one side
PIECES.c_ab_rib = piece(k => {
	for (const z of [-24, 17]) { k.B('stone', -8, 0, z, 32, 22, 7); k.B('moss', -7, 0, z - 0.4, 12, 3, 8); }
	const N = 12;
	for (let i = 0; i <= N; i++) {
		const a = Math.PI * i / N, z = -18.5 * Math.cos(a), y = 20 + 10 * Math.sin(a);
		if (i === 4) continue;                                                      // a voussoir fallen out
		k.C('stone', 8, y - 2, z, 32, 5, 5, [Math.cos(a) * 30, 0, 0]);
	}
	k.B('stone', -8, 29, -24, 32, 3, 48);
	for (let x = -6; x < 24; x += 7) k.B('soot', x, 26, -22 + ((x + 8) % 3) * 2, 3, 3, 3);
});
PIECES.c_ab_springer = piece(k => {
	k.B('stone', -7, 0, -7, 14, 3, 14);
	k.C('stone', 0, 2, -9, 9, 6, 7, [24, 0, 0]); k.C('stone', 0, 6, -15, 9, 5, 7, [42, 0, 0]);
	k.B('moss', -6, 3, -4, 8, 1.5, 9);
});
// a charred roof beam fallen into the nave (zero = the floor, one tile, lying along x): a long sooted timber propped on its end, a stub
PIECES.c_ab_beam = piece(k => {
	k.C('soot', 0, 0, 0, 60, 5, 5, [0, 0, 18]); k.C('bark', -18, 6, 3, 4, 4, 14, [0, 22, 0]);
	k.C('soot', 14, 0, -6, 30, 4, 4, [0, 30, 6]);
});
// a broken wall top (zero = the top of a wall tile): ragged courses knocked off unevenly, moss and grass grown over them, a tuft or a
// sapling in the cracks; four variants
for (let n = 0; n < 4; n++) PIECES['c_ab_cap' + n] = piece(k => {
	const r = (a, b) => ((n * 7 + a * 3 + b * 5) % 9) / 9;
	for (let i = 0; i < 4; i++) {
		const x = -8 + i * 4, hgt = 2 + Math.round(r(i, 1) * 6);
		if (r(i, 2) > 0.2) k.B('stone', x + 0.2, 0, -8 + r(i, 3) * 2, 3.6, hgt, 14 - r(i, 3) * 4);
	}
	k.B('moss', -8, 0, -8, 16, 1.2, 16);
	k.B('moss', -6 + n * 2, 1, -5, 6, 1.5 + (n % 2) * 2, 8);
	if (n % 2 === 0) for (let i = 0; i < 3; i++) k.B('blade', -4 + i * 3 + n, 1, -2 + i * 2, 0.2, 4 + i, 3);
	if (n === 3) { k.B('bark', 2, 0, 1, 1.5, 9, 1.5); k.C('leaf', 2.7, 8, 1.7, 7, 6, 7); }
});
// ---------------------------------------------------------------- the ruined hill (hill_2 burnt hall, hill_3 gaol)
// a charred cruck frame of the burnt hall (zero = the hall floor at the frame's middle; its feet stand in the footing walls at z +-64):
// two curved blades meeting at the apex, a collar between them; 0 whole, 1 the south blade snapped at the knee, 2 only the north
// blade standing, its fallen partner lying across the floor
const hrLimb = (k, [x0, y0, z0], [x1, y1, z1], t) => {    // a charred timber: dense overlapping cubes so it reads as one beam
	const n = Math.max(1, Math.ceil(Math.hypot(x1 - x0, y1 - y0, z1 - z0) / (t * 0.3)));
	for (let i = 0; i <= n; i++) k.C('soot', x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n - t / 2, z0 + (z1 - z0) * i / n, t, t, t);
};
const hrCruck = v => piece(k => {
	const blade = (sz, top) => {
		hrLimb(k, [0, 0, 64 * sz], [0, 58, 54 * sz], 9);
		if (top) hrLimb(k, [0, 58, 54 * sz], [0, 112, 4 * sz], 8);
		else { k.C('soot', 0, 56, 52 * sz, 8, 6, 9, [0, 0, 24]); k.C('bark', 0, 58, 50 * sz, 5, 4, 5); }
	};
	blade(-1, true); blade(1, v === 0);
	if (v === 0) { k.B('soot', -3, 84, -26, 6, 5, 52); k.B('bark', -2, 89, -14, 4, 2, 14); }
	if (v === 1) k.B('soot', -3, 84, -26, 6, 5, 22);
	if (v === 2) { hrLimb(k, [-6, 2, 60], [10, 8, -10], 8); k.C('bark', 12, 2, -14, 10, 4, 8); }
	k.C('soot', 0, 0, 0, 30, 1, 40);
});
for (let v = 0; v < 3; v++) PIECES['c_hr_cruck' + v] = hrCruck(v);
// a charred purlin of the burnt hall's roof, running along x from the cruck it starts at (zero = its underside at that cruck):
// 0 whole to the next cruck three tiles on, 1 burnt through, a stub drooping and splintered
PIECES.c_hr_purlin0 = piece(k => { k.B('soot', 0, 0, -3, 48, 6, 6); k.B('bark', 10, 6, -2, 8, 1, 4); k.B('bark', 32, 6, -2, 6, 1, 4); });
PIECES.c_hr_purlin1 = piece(k => {
	k.B('soot', 0, 0, -3, 14, 6, 6); k.C('soot', 19, -3, 0, 12, 5, 5, [0, 0, -24]); k.C('bark', 25, -7, 0, 4, 3, 3); k.C('flame', 4, 6, 0, 3, 1, 3);
});
// a barred cell door in a gaol wall (zero = the gallery floor; on the -z face of the cell's tile): a stone frame, an iron-barred door
// with a grille, a bolt and a ring, straw spilling under it
PIECES.c_hg_door = piece(k => {
	k.B('stone', -7, 0, -9.4, 3, 30, 2.2); k.B('stone', 4, 0, -9.4, 3, 30, 2.2); k.B('stone', -8, 28, -9.6, 16, 4, 2.6);
	k.B('soot', -4, 0, -8.6, 8, 28, 0.6);
	for (let x = -3.5; x < 4; x += 2.5) k.B('iron', x, 0, -9.3, 1, 28, 1);
	for (const y of [6, 16, 25]) k.B('iron', -4, y, -9.5, 8, 1.2, 1.2);
	k.B('iron', 4, 13, -10.2, 2.5, 3, 1); k.C('iron', -1, 10, -10.4, 3, 3, 0.6); k.C('hay', 0, 0, -11, 10, 1, 4);
});
// the gaol's hanging cage (zero = the walkway floor at the post): a post on the walkway's edge, an arm reaching out over the pit, a
// chain, and a barred iron cage swinging well below the walkway with a scrap of cloth in it
PIECES.c_hg_cage = piece(k => {
	k.B('soot', -3, 0, 3, 6, 64, 6); k.B('soot', -3, 58, -26, 6, 6, 35); hrLimb(k, [0, 38, 6], [0, 60, -8], 4);
	for (let y = 58; y > -12; y -= 4) k.B('soot', -1, y - 3, -23, 2, 3, 2);
	const cy = -50, cz = -22;
	k.B('soot', -11, cy, cz - 11, 22, 3, 22); k.B('soot', -11, cy + 34, cz - 11, 22, 3, 22); k.C('soot', 0, cy + 37, cz, 10, 4, 10);
	for (const [x, z] of [[-11, -11], [9, -11], [-11, 9], [9, 9]]) k.B('soot', x, cy, cz + z, 2, 37, 2);
	for (let i = -6; i <= 6; i += 4) { k.B('soot', i, cy + 3, cz - 11, 1.5, 31, 1.5); k.B('soot', i, cy + 3, cz + 9.5, 1.5, 31, 1.5); k.B('soot', -11, cy + 3, cz + i, 1.5, 31, 1.5); k.B('soot', 9.5, cy + 3, cz + i, 1.5, 31, 1.5); }
	k.B('iron', -11, cy + 17, cz - 11.5, 22, 2, 23);
	k.B('canvas', -7, cy + 3, cz - 6, 13, 8, 11); k.C('rock', 3, cy + 3, cz + 3, 6, 2, 3);
});
// <<< hay keep floors

// the Great Gate (owner 2027-01-01, castle remake; zero = the forecourt floor at the passage's south mouth, tile (13, 5) of
// castle_gate_great): two drum towers four tiles either side of the passage, battered at the foot, slit windows, a corbelled
// parapet and a slate cone with a red pennant; between them the gatehouse front round a rounded arch, the two empty Sigil sockets over
// it, a red banner on each tower; the sealed double door at the far end of the passage, flush with the map's north edge. The
// passage stays open overhead behind the arch, so a unit in it is seen
PIECES.c_cg_gate = piece(k => {
	const round = (m, x, y, z, r, h) => { const a = Math.round(r * 0.55), b = Math.round(r * 0.85); k.C(m, x, y, z, r * 2, h, a * 2); k.C(m, x, y + 0.5, z, a * 2, h - 1, r * 2); k.C(m, x, y + 0.25, z, b * 2, h - 0.5, b * 2); };
	for (const s of [-1, 1]) {
		const x = s * 64, z = 0;
		round('stone', x, 0, z, 38, 14);                                               // the batter
		round('stone', x, 14, z, 34, 90);                                              // the drum
		round('stone', x, 62, z, 35, 3);                                               // a string course
		round('stone', x, 100, z, 37, 6);                                              // the corbelled parapet
		for (let i = 0; i < 12; i++) {                                                 // merlons round the top
			const a = i * Math.PI / 6;
			k.C('stone', x + 33 * Math.cos(a), 106, z + 33 * Math.sin(a), 8, 9, 8, [0, -i * 30, 0]);
		}
		for (const [dx, y] of [[-14, 30], [12, 52], [-4, 78]]) { k.C('soot', x + dx, y, z + 33.5, 3, 11, 1.5); k.C('stone', x + dx, y + 11, z + 33.8, 6, 2, 2); }
		for (let y = 106, w = 64; w > 6; y += 7, w -= 7) k.C('slate', x, y, z, w, 7, w);   // the cone
		k.C('iron', x, 162, z, 2, 16, 2); k.B('banner', x + 1, 170, z - 1, 14, 6, 2);
		k.C('iron', x - s * 20, 86, z + 35, 18, 2, 3); k.C('banner', x - s * 20, 46, z + 35.5, 14, 40, 1.5); k.C('hem', x - s * 20, 44, z + 35.5, 14, 3, 1.5);   // the hung banner
	}
	// the gatehouse front, one tile deep, between the towers: jambs, the arch, the wall over it, its battlements
	for (const x of [-32, 24]) k.B('stone', x, 0, -8, 8, 88, 16);
	k.arc(0, 26, 22, 6, 16);
	k.spandrel(0, 26, 22, -24, 24, 16, () => 88);
	k.B('stone', -34, 86, -10, 68, 3, 20);
	for (const x of [-32, -20, -8, 4, 16, 28]) k.B('stone', x, 89, 6, 6, 8, 4);
	for (const x of [-12, 12]) {                                                       // the Sigil sockets, empty
		k.C('gilt', x, 52, 8.5, 14, 14, 2); k.C('soot', x, 54, 9.2, 9, 10, 1.5); k.C('gilt', x, 66, 8.5, 4, 3, 2);
	}
	k.C('gilt', 0, 50, 8.5, 6, 2, 2); k.C('stone', 0, 48, 8.5, 34, 2, 3);
	// the sealed door at the passage's far end (5.5 tiles north): jambs, lintel, two iron-banded leaves
	for (const x of [-28, 24]) k.B('stone', x, 0, -92, 4, 44, 8);
	k.B('stone', -28, 40, -92, 56, 8, 8);
	k.B('plank', -24, 0, -89, 24, 40, 3); k.B('plank', 0.5, 0, -89, 23.5, 40, 3);
	for (const y of [6, 20, 32]) k.B('iron', -24, y, -86.5, 48, 2, 1);
	k.B('iron', -1, 0, -86.8, 2, 40, 1);
	for (const x of [-6, 4]) k.C('gilt', x, 18, -86, 3, 3, 1.5);
});
// Game-scale pieces (owner 2026-12-31, style_direction.md "Game scale for props and buildings"): props about three units
// tall, a cottage five tiles by four, designed at that size with fixed part sizes so bigger objects get more parts, never
// scaled up. Not yet used by scenes: they take these as their layouts are redone around the bigger footprints.
Object.assign(PIECES, (() => {
	const P = {};
	// a round as a stepped pixel circle of three straight boxes (two crossed squares read as a star)
	const ab = r => [Math.round(r * 0.55), Math.round(r * 0.85)];
	const oct = (k, m, x, y, z, r, h) => { const [a, b] = ab(r); k.C(m, x, y, z, r * 2, h, a * 2); k.C(m, x, y, z, a * 2, h, r * 2); k.C(m, x, y, z, b * 2, h, b * 2); };
	const vround = (k, m, x, y, z, r, t) => { const [a, b] = ab(r); k.C(m, x, y - a, z, r * 2, a * 2, t); k.C(m, x, y - r, z, a * 2, r * 2, t); k.C(m, x, y - b, z, b * 2, b * 2, t); };   // upright, facing z
	const cask = (k, x, z, r, h) => { oct(k, 'plank', x, 0, z, r, h); for (const y of [3, h - 5]) oct(k, 'iron', x, y, z, r + 0.5, 2); oct(k, 'bark', x, h, z, r - 1, 1); };
	const wheel = (k, x, y, z, r, s) => {   // a spoked wheel on the side s of a cart: iron tyre, plank face, two spokes, hub
		vround(k, 'iron', x, y, z, r, 3); vround(k, 'plank', x, y, z + s, r - 3, 3);
		k.C('bark', x, y - r + 3, z + s * 2, 3, r * 2 - 6, 2); k.C('bark', x, y - 1.5, z + s * 2, r * 2 - 6, 3, 2);
		k.C('iron', x, y - 3, z + s * 3, 6, 6, 3); };
	const win = (k, x, y, z, w = 12, h = 14) => {   // the kit's window at this scale: dark opening, lintel, sill, mullion, shutters
		k.C('soot', x, y, z, w, h, 1.5); k.C('bark', x, y + h, z, w + 4, 3, 2.5); k.C('stone', x, y - 2, z + 0.5, w + 4, 2, 3);
		k.C('bark', x, y, z + 0.5, 2, h, 1); for (const s of [-1, 1]) k.C('plank', x + s * (w / 2 + 2.5), y, z, 4, h, 2); };
	const winX = (k, x, z, y, s, w = 12, h = 14) => {   // the same window on an east (s = 1) or west (s = -1) face at x
		k.C('soot', x, y, z, 1.5, h, w); k.C('bark', x + s * 0.5, y + h, z, 2.5, 3, w + 4); k.C('stone', x + s * 0.5, y - 2, z, 3, 2, w + 4);
		k.C('bark', x + s * 0.5, y, z, 1, h, 2); for (const d of [-1, 1]) k.C('plank', x, y, z + d * (w / 2 + 2.5), 2, h, 4); };
	const crate = (k, x, y, z, s, yaw) => {   // a framed crate: plank body, bark corner posts and top rims, the lid sunk inside
		const r = yaw ? [0, yaw, 0] : undefined, p = yaw ? [x, y + s / 2, z] : undefined, e = s / 2 - 1.5;
		k.C('plank', x, y, z, s - 2, s - 1, s - 2, r, p);
		for (const dx of [-1, 1]) for (const dz of [-1, 1]) k.C('bark', x + dx * e, y, z + dz * e, 3, s, 3, r, p);
		for (const d of [-1, 1]) { k.C('bark', x, y + s - 3, z + d * e, s, 3, 3, r, p); k.C('bark', x + d * e, y + s - 3, z, 3, 3, s, r, p); } };

	// a market stall, three tiles by two, ~62 tall at the back: counter, shelves behind, striped awning with a valance
	const stallFrame = k => {   // counter, posts, back board and shelves, striped awning with its valance
		k.B('plank', -22, 0, 0, 44, 17, 14);                                         // counter
		for (const x of [-23, 19]) k.B('bark', x, 0, 11, 4, 18, 4);                  // its front legs
		k.B('bark', -24, 17, -1, 48, 3, 17);                                         // counter top
		for (const x of [-22, 18]) { k.B('bark', x, 0, -14, 4, 62, 4); k.B('bark', x, 20, 11, 4, 30, 4); }   // posts, back and front
		k.B('plank', -18, 20, -14, 36, 32, 2);                                       // back board
		for (const y of [30, 42]) k.B('bark', -18, y, -12, 36, 3, 7);                // two shelves
		k.B('stripe', -26, 55, -17, 52, 3, 34, [22.5, 0, 0], [0, 56.5, 0]);          // awning, low at the front
		k.B('stripe', -26, 47, 14, 52, 3, 3);                                        // valance
		for (let x = -24; x < 24; x += 10) k.B('roof', x, 43, 14.5, 6, 4, 2);        // its scallops
	};
	P.c_gs_stall = piece(k => {
		stallFrame(k);
		k.C('burlap', -12, 33, -9, 7, 7, 5); k.C('hay', -3, 33, -9, 8, 5, 5); k.C('plank', 7, 33, -9, 7, 6, 5); k.C('roof', 7, 39, -9, 5, 2, 4);
		k.C('hay', -9, 45, -9, 10, 4, 5); k.C('canvas', 5, 45, -9, 10, 5, 5);
		for (const [x, m] of [[-15, 'roof'], [-5, 'hay'], [5, 'burlap']]) { k.C('plank', x, 20, 6, 8, 4, 8); k.C(m, x, 24, 6, 6, 2, 6); }   // baskets of goods
		k.C('hay', 15, 20, 6, 7, 3, 5); k.C('hay', 15, 23, 6, 5, 3, 4);              // loaves
		cask(k, 29, 8, 5, 14);                                                       // a cask beside
	});
	// a hand cart, two tiles long plus shafts, spoked wheels ~24 across, stakes and a load
	P.c_gs_cart = piece(k => {
		k.B('plank', -20, 14, -11, 40, 4, 22);                                       // bed
		for (const z of [-12, 9]) k.B('plank', -20, 18, z, 40, 9, 3);                // sides
		k.B('plank', -21, 18, -9, 3, 9, 18); k.B('plank', 18, 18, -9, 3, 12, 18);    // tail and front board
		for (const x of [-18, -6, 6, 16]) for (const z of [-14, 11]) k.B('bark', x, 14, z, 3, 16, 3);   // stakes
		k.C('bark', 0, 10.5, 0, 6, 3, 30);                                           // axle
		for (const s of [-1, 1]) wheel(k, 0, 12, s * 15, 12, s);
		for (const z of [-8, 5]) k.B('bark', 20, 10, z, 26, 3, 3, [0, 0, -15], [20, 11.5, z + 1.5]);   // shafts down to the ground
		k.B('bark', 42, 4, -8, 3, 3, 16);                                            // their crossbar
		k.C('burlap', -12, 18, -3, 11, 10, 10); k.C('hay', -12, 28, -3, 4, 2, 4);    // sacks, tied
		k.C('burlap', -2, 18, 3, 10, 9, 9); k.C('hay', -2, 27, 3, 4, 2, 4);
		k.C('hay', -14, 18, 5, 8, 5, 6);                                             // a hay bundle
		oct(k, 'plank', 9, 18, -4, 5, 13); for (const y of [20, 28]) oct(k, 'iron', 9, y, -4, 5.5, 2);   // a cask
	});
	// a well, two tiles, ~58 tall: stone ring with a cap, two posts, a drum and crank, gable roof, a hanging bucket
	P.c_gs_well = piece(k => {
		oct(k, 'stone', 0, 0, 0, 14, 13); oct(k, 'rock', 0, 13, 0, 15, 3); oct(k, 'water', 0, 16, 0, 11, 1);
		for (const x of [-18, 14]) k.B('bark', x, 0, -2, 4, 52, 4);                  // posts
		k.B('bark', -20, 52, -2, 40, 4, 4);                                          // ridge beam
		k.C('bark', 0, 34.5, 0, 36, 3, 3);                                           // axle
		k.C('plank', 0, 32, 0, 22, 8, 4); k.C('plank', 0, 34, 0, 22, 4, 8); k.C('plank', 0, 32.5, 0, 22, 7, 7);   // rope drum, stepped round
		k.B('bark', 18, 34.5, -1.5, 4, 3, 3); k.B('bark', 21, 27, -1.5, 3, 11, 3); k.B('bark', 21, 27, -5, 3, 3, 4);   // crank
		k.C('canvas', 0, 25, 3, 2, 8, 2); k.C('plank', 0, 18, 3, 7, 7, 7); k.C('iron', 0, 22, 3, 8, 2, 8);   // rope and bucket
		for (const d of [1, -1]) k.C('roof', 0, 50, d * 9, 42, 3, 20, [d * 35, 0, 0], [0, 51.5, d * 9]);   // roof
		k.C('plank', 10, 16, 10, 6, 6, 6); k.C('iron', 10, 19, 10, 7, 2, 7);         // a bucket on the rim
	});
	// a stack of goods: a big framed crate, a smaller one turned on top, a cask, a sack
	P.c_gs_crates = piece(k => {
		crate(k, -4, 0, 0, 22); crate(k, -5, 22, -1, 14, 22.5);
		cask(k, 14, 8, 7, 22);
		k.C('burlap', 13, 0, -9, 9, 10, 8); k.C('hay', 13, 10, -9, 4, 2, 4);
	});
	// a fence tile, one tile long so runs join: a post with a cap, two rails, the gap open
	P.c_gs_fence = piece(k => {
		k.B('bark', -8, 0, -2.5, 5, 30, 5); k.C('bark', -5.5, 30, 0, 7, 2, 7);
		for (const y of [9, 21]) k.B('plank', -8, y, -1.5, 16, 4, 3);
	});
	// a cottage designed at the same scale, five tiles by four: stone ground floor, jettied timber and plaster upper floor,
	// stepped gable roof with the timbered gable to the front, chimney; parts keep the kit's sizes, the house gets more of them
	P.c_gs_cottage = piece(k => {
		const W = 80, D = 64, hw = 40, hd = 32;
		k.B('stone', -hw, -8, -hd, W, 38, D);                                        // ground floor
		k.B('stone', -hw - 1, 28, -hd - 1, W + 2, 3, D + 2);                         // string course
		k.B('plaster', -hw + 1, 31, -hd - 2, W - 2, 30, D + 4);                      // upper floor, out over the street
		for (const y of [31, 45, 58]) k.B('bark', -hw, y, -hd - 3, W, 3, D + 6);     // rails
		for (const x of [-hw, -21, -2, 17, hw - 4]) for (const z of [hd - 1, -hd - 3]) k.B('bark', x, 31, z, 4, 30, 4);   // posts, front and back
		for (const x of [-hw - 1, hw - 3]) for (const z of [-12, 10]) k.B('bark', x, 31, z, 4, 30, 4);              // posts, the sides
		for (const [x, d] of [[-11.5, 1], [-11.5, -1]]) k.C('bark', x + d * 4, 33, hd + 1.5, 3, 13, 2, [0, 0, d * 30]);   // a braced bay
		for (const x of [-30.5, 7.5, 26.5]) win(k, x, 47, hd + 1.5);                // upper windows
		k.C('soot', -6, 0, hd + 0.5, 18, 31, 1.5); k.C('plank', -6, 0, hd + 0.5, 14, 28, 2);   // door
		k.C('bark', -6, 28, hd + 1, 20, 4, 3); k.C('iron', -1, 13, hd + 2, 2, 2, 1); k.C('stone', -6, -1, hd + 2, 20, 2, 5);
		for (const x of [-28, 20]) win(k, x, 12, hd + 0.5);
		for (const sd of [-1, 1]) { for (const z of [-23, 1, 24]) winX(k, sd * (hw + 1.5), z, 47, sd, 8); winX(k, sd * (hw + 0.5), 0, 12, sd); }   // side windows                          // ground windows
		const steps = 8, rise = 40;
		for (let i = 0; i < steps; i++) {
			const w = Math.round((W + 8) * (1 - i / steps)), h = rise / steps;
			k.C('roof', 0, 61 + i * h, 0, w, h, D + 10); if (w > 8) k.C('plaster', 0, 61 + i * h - 0.5, 0, w - 8, h, D + 11);
		}
		k.C('bark', 0, 61 + rise, 0, 4, 3, D + 12);                                  // ridge
		const z = hd + 6;                                                            // the gable timbers
		k.C('bark', 0, 61, z, 3, rise - 2, 1.5); k.C('bark', 0, 61, z, W - 6, 3, 1.5); k.C('bark', 0, 77, z, 44, 3, 1.5);
		for (const d of [-1, 1]) k.C('bark', d * 16, 63, z, 3, 22, 1.5, [0, 0, d * 45]);
		win(k, 0, 66, z - 0.5, 8, 8);                                                // a loft window
		k.B('stone', 22, 61, -22, 10, 48, 10); k.B('soot', 23, 109, -21, 8, 2, 8);  // chimney
		cask(k, 14, hd + 6, 5, 14);                                                  // a cask by the door
		k.B('bark', -hw - 7, 0, -20, 6, 22, 30); for (let i = 0; i < 3; i++) k.B('plank', -hw - 8, 22 + i * 2, -21 + i * 2, 8, 2, 32 - i * 4);   // woodpile under a lean-to
	});
	const xround = (k, m, x, y, z, r, len) => { const [a, b] = ab(r); k.C(m, x, y - a, z, len, a * 2, r * 2); k.C(m, x, y - r, z, len, r * 2, a * 2); k.C(m, x, y - b, z, len, b * 2, b * 2); };   // lying along x
	// the cloth seller's stall: the same frame, bolts on the counter, folded cloth on the shelves, a length hung by the post
	P.c_gs_stall_cloth = piece(k => {
		stallFrame(k);
		for (const [x, m] of [[-13, 'banner'], [1, 'canvas'], [14, 'hay']]) xround(k, m, x, 24, 6, 4, 11);
		for (const [x, ms] of [[-10, ['banner', 'canvas', 'banner']], [7, ['hay', 'stripe']]]) ms.forEach((m, i) => k.C(m, x, 33 + i * 3, -9, 11, 3, 6));
		k.C('canvas', -9, 45, -9, 12, 4, 6); k.C('banner', 6, 45, -9, 10, 5, 6);
		k.B('banner', -20, 26, 12, 9, 18, 2); k.B('canvas', 11, 30, 12, 8, 14, 2);
	});
	// a washing line three tiles long, along x: two posts with crosspieces, the line, cloths of different lengths, a basket
	P.c_gs_washing = piece(k => {
		for (const x of [-24, 20]) { k.B('bark', x, 0, -2, 4, 44, 4); k.B('bark', x, 40, -5, 4, 3, 10); }
		k.B('burlap', -20, 40, -1, 40, 2, 2);
		for (const [x, h, w, m] of [[-17, 16, 10, 'canvas'], [-5, 12, 9, 'banner'], [6, 19, 12, 'canvas'], [16, 10, 6, 'hay']]) k.C(m, x, 40 - h, 0, w, h, 3);
		oct(k, 'plank', -9, 0, 9, 6, 7); k.C('canvas', -9, 7, 9, 8, 3, 9);
	});
	// a bee shelter: three straw skeps on a bench, a short thatch on two back posts (the skeps stay seen)
	P.c_gs_hives = piece(k => {
		k.B('plank', -24, 10, -7, 48, 3, 14); for (const x of [-22, 18]) k.B('bark', x, 0, -6, 4, 10, 12);
		for (const x of [-14, 0, 14]) { [[7, 6], [6, 5], [4, 4], [2, 3]].reduce((y, [r, h]) => { oct(k, 'hay', x, y, 0, r, h); return y + h; }, 13); k.B('soot', x - 2, 13, 6.5, 4, 3, 1.5); }
		for (const x of [-26, 22]) k.B('bark', x, 0, -12, 4, 46, 4);
		k.B('bark', -27, 42, -12, 54, 4, 4); k.B('hay', -29, 42, -17, 58, 4, 16, [22.5, 0, 0], [0, 44, -9]);
	});
	// a vine arbour: four posts, lintels, slats over the top, leaf climbing the posts and spread over the slats, a bench under
	P.c_gs_arbour = piece(k => {
		for (const x of [-22, 18]) for (const z of [-14, 10]) k.B('bark', x, 0, z, 4, 40, 4);
		for (const z of [-14, 10]) k.B('bark', -25, 38, z, 50, 4, 4);
		for (let x = -20; x <= 20; x += 8) k.B('bark', x - 1.5, 42, -17, 3, 3, 34);
		for (const [x, z, y] of [[-16, -8, 44], [-4, 5, 45], [8, -7, 44], [18, 6, 45], [-11, 11, 43], [13, 13, 43], [2, -15, 43]]) k.C('leaf', x, y, z, 11, 6, 10);
		for (const [x, z] of [[-20, -12], [20, 12], [-20, 12]]) for (let i = 0; i < 4; i++) k.C('leaf', x + (i % 2 ? 2 : -2), 6 + i * 8, z, 7, 7, 7);
		k.B('plank', -14, 10, -5, 28, 3, 10); k.B('plank', -14, 13, -6, 28, 10, 3); for (const x of [-14, 11]) k.B('bark', x, 0, -4, 3, 10, 8);
	});
	// a log pile three tiles long: six logs in three rows with their cut ends showing, stakes at the sides, a chopping block
	P.c_gs_logs = piece(k => {
		for (const [z, y] of [[-12, 6], [0, 6], [12, 6], [-6, 16], [6, 16], [0, 26]]) { xround(k, 'bark', -2, y, z, 6, 40); xround(k, 'burlap', -2, y, z, 5, 42); }
		for (const x of [-19, 13]) for (const z of [-20, 17]) k.B('bark', x, 0, z, 4, 26, 4);
		oct(k, 'bark', 30, 0, 10, 6, 10); oct(k, 'plank', 30, 10, 10, 5, 1);
		k.C('bark', 29, 11, 10, 3, 13, 3, [0, 0, 22.5], [29, 11, 10]); k.C('iron', 26, 21, 10, 6, 5, 3, [0, 0, 22.5], [29, 11, 10]);
	});
	// a hay rick (owner 2027-01-01: the round stepped rick read as a beehive): a long square stack on a plank floor raised on
	// mushroom staddle stones, a steep thatched ridge roof with straw finials, pegged rope bands over it, a ladder against the
	// end and loose hay at the foot; about the same size as before, two and a half tiles by two (zero = the plot, tile middle)
	P.c_gs_rick = piece(k => {
		for (const x of [-14, 0, 14]) for (const z of [-11, 11]) { oct(k, 'stone', x, 0, z, 2, 5); k.C('stone', x, 5, z, 7, 2, 7); }
		k.C('plank', 0, 7, 0, 40, 2, 32);
		k.C('hay', 0, 9, 0, 36, 26, 28); k.C('hay', 0, 14, 0, 38, 14, 30);
		for (const x of [-12, 0, 12]) for (const z of [-15.5, 15.5]) k.C('burlap', x, 11, z, 2, 23, 1);
		k.C('hay', 0, 35, 0, 42, 3, 34);
		for (let i = 0; i < 7; i++) { const d = 34 - i * 5, y = 38 + i * 3; k.C(i % 2 ? 'wheat' : 'hay', 0, y, 0, 42 - i, 3, d);
			for (const x of [-12, 0, 12]) for (const z of [-1, 1]) k.C('burlap', x, y, z * (d / 2 - 0.5), 2, 3, 1.5); }
		k.C('hay', 0, 59, 0, 38, 3, 5); for (const x of [-19, 19]) { k.C('bark', x, 57, 0, 3, 9, 3); k.C('hay', x, 66, 0, 4, 3, 4); }
		for (const z of [-6, 4]) k.B('bark', 22, 0, z, 3, 46, 3, [0, 0, 20], [23.5, 0, z + 1.5]);
		for (let y = 6; y < 42; y += 8) k.B('bark', 22 - Math.round(y * 0.36), y, -6, 3, 3, 13);
		k.C('hay', -10, 0, 19, 12, 3, 6); k.C('hay', 9, 0, -19, 9, 2, 6); k.C('hay', -16, 0, -18, 6, 2, 5);
	});
	// a stack of square hay bales, each with two bands, and a pitchfork leant on it
	P.c_gs_bales = piece(k => {
		const bale = (x, y, z, w, d) => { k.C('hay', x, y, z, w, 11, d); for (const s of [-1, 1]) w > d ? k.C('burlap', x + s * 5, y, z, 2, 12, d + 1) : k.C('burlap', x, y, z + s * 5, w + 1, 12, 2); };
		for (const x of [-11, 11]) for (const z of [-7, 7]) bale(x, 0, z, 21, 13);
		for (const x of [-7, 7]) bale(x, 11, 0, 13, 21); bale(0, 22, 1, 21, 13);
		k.B('bark', 22, 0, 10, 3, 36, 3, [0, 0, 15], [23.5, 0, 11.5]); k.C('iron', 14, 33, 11.5, 8, 3, 3, [0, 0, 15], [23.5, 0, 11.5]);
	});
	// a wash tub with its water, two buckets with handles, a stool
	P.c_gs_tub = piece(k => {
		oct(k, 'plank', 0, 0, 0, 11, 10); for (const y of [2, 7]) oct(k, 'iron', 0, y, 0, 11.5, 2); oct(k, 'water', 0, 10, 0, 9, 1);
		for (const [x, z] of [[16, 9], [-15, 11]]) { oct(k, 'plank', x, 0, z, 4, 8); oct(k, 'iron', x, 5, z, 4.5, 2); k.C('iron', x, 11, z, 9, 2, 2); for (const s of [-1, 1]) k.C('iron', x + s * 3.5, 8, z, 2, 4, 2); }
		oct(k, 'plank', 14, 10, -12, 5, 3); for (const [dx, dz] of [[-3, -2], [3, -2], [0, 3]]) k.C('bark', 14 + dx, 0, -12 + dz, 3, 10, 3);
	});
	// harvest stooks: three bundles of five sheaves standing together, tied, their ears spread at the top
	P.c_gs_sheaves = piece(k => {   // harvest stooks: tied bundles narrowing up, the ears spread at the top
		for (const [cx, cz, t] of [[-14, -6, 0], [12, -8, 2], [0, 10, 1]]) {
			[[7, 10], [6, 6], [4, 5], [5, 3], [2, 2 + t]].reduce((y, [r, h]) => { oct(k, 'hay', cx, y, cz, r, h); return y + h; }, 0);
			oct(k, 'burlap', cx, 10, cz, 6.5, 2);
		}
	});
	// ---- batch 2: camp and war
	// a ridge tent three tiles long in brown waxed canvas (owner 2027-01-01: the pale canvas washed out), its door to the front: sloped canvas over a ridge pole, low walls, stepped gables, open flaps
	P.c_gs_tent = piece(k => {
		for (const s of [-1, 1]) { k.C('burlap', s * 11, 20.5, 0, 32, 3, 46, [0, 0, -s * 45], [s * 11, 22, 0]); k.B('canvas', s > 0 ? 20 : -23, 0, -22, 3, 12, 44); }
		k.C('bark', 0, 32, 0, 5, 5, 54);
		for (const z of [-21.5, 21.5]) { for (let y = 0; y < 34; y += 4) { const hw = y < 11 ? 22 : Math.max(2, 22 - (y - 11)); k.C('burlap', 0, y, z, hw * 2, 4, 3); } k.C('bark', 0, 0, z + Math.sign(z) * 2, 5, 34, 5); }
		k.C('soot', 0, 0, 23.5, 14, 20, 1.5); for (const s of [-1, 1]) k.C('canvas', s * 10, 0, 25, 6, 19, 3);
		for (const [x, z] of [[-27, -24], [27, -24], [-27, 24], [27, 24]]) k.C('bark', x, 0, z, 4, 6, 4);
		xround(k, 'banner', 16, 4, 30, 4, 14); oct(k, 'stone', -16, 0, 31, 5, 3); oct(k, 'iron', -16, 3, 31, 4, 7);
	});
	// a cook fire with a roasting spit: a ring of stones, ash and flames, forked uprights, the spit and its roast, log seats, a pot
	P.c_gs_spit = piece(k => {
		for (let i = 0; i < 8; i++) { const a = i * Math.PI / 4; k.C('stone', Math.round(Math.cos(a) * 11), 0, Math.round(Math.sin(a) * 11), 6, 5, 6); }
		oct(k, 'soot', 0, 0, 0, 8, 2); k.C('flame', 0, 2, 0, 12, 7, 9); k.C('flame', 0, 9, 0, 7, 5, 6); k.C('hay', 0, 14, 0, 4, 5, 4);
		for (const x of [-17, 17]) { k.C('bark', x, 0, 0, 5, 26, 5); for (const s of [-1, 1]) k.C('bark', x, 26, s * 3, 5, 6, 3); }
		k.C('iron', 0, 22, 0, 42, 3, 3); xround(k, 'burlap', 0, 22, 0, 6, 16); k.C('bark', 22, 18, 0, 3, 8, 3);
		for (const [x, z] of [[-20, -18], [20, -18]]) xround(k, 'bark', x, 5, z, 5, 18);
		oct(k, 'iron', -22, 0, 14, 5, 8); oct(k, 'soot', -22, 8, 14, 4, 1);
	});
	// a hide-drying rack: two posts and bars, a hide laced into an inner frame, furs heaped at its foot, a scraping stool
	P.c_gs_hides = piece(k => {
		for (const x of [-18, 18]) k.C('bark', x, 0, 0, 5, 44, 5); for (const y of [4, 40]) k.C('bark', 0, y, 0, 44, 5, 5);
		k.C('bark', 0, 9, 1, 30, 3, 3); k.C('bark', 0, 35, 1, 30, 3, 3); for (const x of [-14, 14]) k.C('bark', x, 9, 1, 3, 29, 3);
		k.C('canvas', 0, 12, 1, 24, 22, 2); k.C('burlap', 0, 17, 2, 16, 10, 1.5);
		for (const [x, z, w] of [[-8, 9, 14], [4, 11, 12]]) k.C('canvas', x, 0, z, w, 4, 9); k.C('burlap', -2, 4, 10, 12, 3, 8);
		oct(k, 'bark', 22, 0, 10, 5, 11); k.C('iron', 22, 11, 10, 8, 2, 3);
	});
	// a standing brazier two units tall: four splayed iron legs, a bowl with a rim, coals and a tall flame
	P.c_gs_brazier = piece(k => {
		for (const [x, z, r] of [[-6, 0, [0, 0, -22.5]], [6, 0, [0, 0, 22.5]], [0, -6, [22.5, 0, 0]], [0, 6, [-22.5, 0, 0]]]) k.C('iron', x, 0, z, 4, 32, 4, r, [x, 0, z]);
		oct(k, 'iron', 0, 0, 0, 9, 3); oct(k, 'iron', 0, 28, 0, 10, 6); oct(k, 'iron', 0, 33, 0, 11, 2); oct(k, 'soot', 0, 35, 0, 8, 1);
		k.C('flame', 0, 35, 0, 13, 8, 13); k.C('flame', 0, 43, 0, 8, 6, 8); k.C('hay', 0, 49, 0, 4, 6, 4);
	});
	// a mantlet: a wheeled wall of planks to shelter behind, battens on its face, a spy-hole, two props behind
	P.c_gs_mantlet = piece(k => {
		k.B('plank', -22, 4, -2, 44, 40, 4); for (const x of [-20, -7, 6, 18]) k.B('bark', x - 1, 4, 2, 5, 40, 2); k.B('bark', -23, 38, 1.5, 46, 5, 3);
		k.C('soot', 0, 28, 4.5, 6, 6, 1);
		for (const x of [-14, 14]) k.C('bark', x, 0, -14, 5, 34, 5, [22.5, 0, 0], [x, 0, -14]);
		for (const s of [-1, 1]) { xround(k, 'plank', s * 25, 7, 0, 7, 4); xround(k, 'iron', s * 27, 7, 0, 3, 3); }
	});
	// a row of sharpened stakes, three tiles long: six stakes of different heights, pointed, lashed by two ropes, on a beam
	P.c_gs_stakes = piece(k => {
		[36, 42, 34, 40, 38, 44].forEach((h, i) => { const x = -20 + i * 8; k.C('bark', x, 0, 0, 6, h, 6); k.C('bark', x, h, 0, 4, 4, 4); k.C('plank', x, h + 4, 0, 3, 3, 3); });
		for (const y of [10, 26]) k.B('burlap', -24, y, 3, 48, 3, 3);
		xround(k, 'bark', 0, 3, -6, 3, 48); k.C('rock', 18, 0, 9, 7, 4, 6);
	});
	// a cheval de frise: a log along x with pointed stakes crossing through it, four pairs
	P.c_gs_chevfrise = piece(k => {
		xround(k, 'bark', 0, 12, 0, 5, 48);
		for (let x = -18; x <= 18; x += 12) for (const a of [45, -45]) { k.C('bark', x, -4, 0, 5, 32, 5, [a, 0, 0], [x, 12, 0]); }
		for (const s of [-1, 1]) xround(k, 'burlap', s * 25, 12, 0, 6, 3);
	});
	// a weapon rack: two posts and bars, three spears stood against it, two round shields hung on the front, one at its foot
	P.c_gs_weaponrack = piece(k => {
		for (const x of [-18, 18]) k.C('bark', x, 0, 0, 5, 40, 5); for (const y of [14, 34]) k.C('bark', 0, y, 0, 44, 5, 5);
		for (const x of [-12, -3, 6]) { k.C('bark', x, 0, -4, 4, 46, 4); k.C('iron', x, 46, -4, 5, 7, 4); k.C('iron', x, 53, -4, 3, 3, 3); }
		for (const x of [-9, 9]) { vround(k, 'banner', x, 22, 4, 8, 3); k.C('iron', x, 19, 6, 6, 6, 2); }
		vround(k, 'banner', 22, 8, 8, 8, 3); k.C('iron', 22, 5, 10, 6, 6, 2);
	});
	// a field forge, three tiles by two: an open shed with a pent roof, a stone hearth with its fire and hood, an anvil on a
	// stump, a quench tub, bellows, tools hung on the back beam
	P.c_gs_forge = piece(k => {
		for (const x of [-22, 18]) { k.B('bark', x, 0, -16, 4, 50, 4); k.B('bark', x, 0, 12, 4, 38, 4); }
		k.B('bark', -24, 46, -16, 48, 4, 4); k.B('bark', -24, 34, 12, 48, 4, 4);
		k.B('roof', -27, 40, -20, 54, 4, 38, [17, 0, 0], [0, 42, -1]);
		k.B('stone', -20, 0, -14, 20, 16, 16); k.C('soot', -10, 16, -6, 14, 1, 10); k.C('flame', -10, 17, -6, 10, 4, 7); k.C('hay', -10, 21, -6, 4, 4, 4);
		k.B('stone', -17, 16, -15, 14, 22, 6); k.B('stone', -15, 38, -14, 10, 10, 5);
		k.C('canvas', -24, 8, -2, 6, 8, 12); k.C('plank', -24, 16, -2, 8, 3, 14);
		oct(k, 'bark', 6, 0, 2, 5, 10); k.C('iron', 6, 10, 2, 12, 5, 6); k.C('iron', 6, 15, 2, 16, 4, 7); k.C('iron', 15, 15, 2, 4, 3, 4);
		oct(k, 'plank', 22, 0, 4, 6, 9); oct(k, 'water', 22, 9, 4, 5, 1);
		for (const x of [2, 8, 14]) { k.B('iron', x, 28, -15, 3, 14, 3); k.B('iron', x - 1, 26, -15, 5, 4, 3); }
	});
	// ---- batch 3: work and odd props
	// a winch: a rope drum between two A-frames, a crank, rope wound on it and run out along the ground, a coil beside
	P.c_gs_winch = piece(k => {
		for (const x of [-15, 15]) { k.C('bark', x, 0, -7, 5, 28, 5, [22.5, 0, 0], [x, 0, -7]); k.C('bark', x, 0, 7, 5, 28, 5, [-22.5, 0, 0], [x, 0, 7]); k.C('bark', x, 8, 0, 5, 5, 20); }
		xround(k, 'bark', 0, 24, 0, 6, 34); xround(k, 'burlap', 0, 24, 0, 7, 16);
		k.C('bark', 20, 22, 0, 5, 5, 5); k.C('bark', 22, 14, 0, 5, 12, 5); k.C('bark', 22, 12, 4, 5, 5, 10);
		k.C('burlap', 0, 0, 14, 5, 4, 22); oct(k, 'burlap', -22, 0, 12, 6, 4); oct(k, 'soot', -22, 3, 12, 3, 2);
	});
	// a mine lamp on a post: a bracket arm, a hanging lantern with its flame, stones round the foot
	P.c_gs_minelamp = piece(k => {
		k.C('bark', 0, 0, 0, 6, 46, 6); k.C('bark', 0, 40, 6, 5, 5, 16); k.C('bark', 0, 32, 4, 5, 10, 5, [22.5, 0, 0], [0, 32, 2]);
		k.C('iron', 0, 34, 12, 4, 6, 4); k.C('iron', 0, 32, 12, 10, 3, 10); k.C('flame', 0, 22, 12, 7, 10, 7);
		for (const s of [-1, 1]) for (const t of [-1, 1]) k.C('iron', s * 4, 22, 12 + t * 4, 3, 10, 3); k.C('iron', 0, 20, 12, 10, 3, 10);
		for (const [x, z] of [[-6, -4], [5, -5], [6, 5], [-5, 6]]) k.C('stone', x, 0, z, 7, 5, 7);
	});
	// a heap of ore: dark chunks with iron glints, a pick leant on it, a basket of picked ore
	P.c_gs_ore = piece(k => {
		for (const [x, y, z, s] of [[-8, 0, -4, 14], [5, 0, -6, 12], [0, 0, 6, 12], [-10, 0, 8, 9], [-2, 9, -2, 11], [6, 8, 2, 8], [-4, 17, 0, 7]]) k.C('soot', x, y, z, s, Math.round(s * 0.8), s, [0, 22.5, 0], [x, y, z]);
		for (const [x, y, z] of [[-6, 10, 5], [7, 6, -1], [-1, 19, 3], [-12, 6, -3]]) k.C('iron', x, y, z, 4, 3, 4);
		k.C('bark', 16, 0, 6, 5, 34, 5, [0, 0, 22.5], [16, 0, 6]); k.C('iron', 6, 30, 6, 16, 4, 5, [0, 0, 22.5], [16, 0, 6]);
		oct(k, 'plank', 18, 0, -10, 6, 9); oct(k, 'soot', 18, 9, -10, 5, 2);
	});
	// cut stone blocks: three squared stones, one with wedges driven in, a lever and a mallet
	P.c_gs_blocks = piece(k => {
		k.C('stone', -8, 0, -4, 22, 14, 16); k.C('stone', 12, 0, 2, 16, 12, 14, [0, 22.5, 0]); k.C('stone', -6, 14, -4, 16, 11, 12, [0, 11.25, 0]);
		for (const x of [-12, -6, 0]) k.C('iron', x, 25, -4, 3, 4, 5);
		k.C('bark', 4, 0, 14, 5, 5, 34, [0, 22.5, 0]); oct(k, 'bark', -16, 0, 12, 4, 8); k.C('bark', -16, 8, 12, 5, 12, 5); k.C('plank', -16, 20, 12, 10, 6, 6);
	});
	// a felled stump: a broad stepped trunk with root flares, its cut top, the axe still in it, split logs and chips
	P.c_gs_stump = piece(k => {
		oct(k, 'bark', 0, 0, 0, 11, 14); oct(k, 'burlap', 0, 14, 0, 10, 1);
		for (const [x, z, w, d] of [[-12, 0, 8, 10], [12, 0, 8, 10], [0, -12, 10, 8], [0, 12, 10, 8]]) k.C('bark', x, 0, z, w, 6, d);
		k.C('soot', 2, 12, 0, 3, 3, 8); k.C('iron', 2, 13, 0, 4, 6, 10, [0, 0, 22.5], [2, 15, 0]); k.C('bark', -5, 15, 0, 18, 5, 5, [0, 0, 22.5], [2, 15, 0]);
		for (const [x, z, r] of [[18, 10, 22.5], [20, -6, -22.5]]) k.C('plank', x, 0, z, 14, 6, 7, [0, r, 0]);
		for (const [x, z] of [[-14, 14], [8, 16], [-18, -10], [14, -14]]) k.C('plank', x, 0, z, 5, 3, 4, [0, 30, 0]);
	});
	// arms left in the grass: two round shields, two spears, a helm
	P.c_gs_fallenarms = piece(k => {
		oct(k, 'banner', -10, 0, -4, 9, 3); oct(k, 'iron', -10, 3, -4, 3, 2);
		k.C('banner', 10, 0, 6, 16, 4, 16, [22.5, 22.5, 0], [10, 2, 6]); k.C('iron', 10, 4, 6, 5, 3, 5, [22.5, 22.5, 0], [10, 2, 6]);
		for (const [x, z, r] of [[0, 0, 22.5], [2, -10, -45]]) { k.C('bark', x, 0, z, 44, 5, 5, [0, r, 0]); }
		k.C('iron', 20, 0, -8, 8, 5, 6, [0, -45, 0]);
		[[7, 4], [6, 3], [4, 3]].reduce((y, [r, h]) => { oct(k, 'iron', -14, y, 12, r, h); return y + h; }, 0); k.C('soot', -14, 2, 18.5, 8, 3, 2);
	});
	// a wayside shrine about three units tall: stepped plinth, a pillar, a gabled niche with a lit lantern, candles and flowers
	P.c_gs_shrine = piece(k => {
		k.C('stone', 0, 0, 0, 26, 5, 26); k.C('stone', 0, 5, 0, 20, 5, 20); k.C('stone', 0, 10, 0, 12, 26, 12);
		k.C('stone', 0, 36, 0, 18, 4, 16); k.C('stone', 0, 40, 0, 14, 14, 12);
		for (const s of [-1, 1]) k.C('roof', s * 5, 53, 0, 13, 4, 18, [0, 0, -s * 35], [s * 5, 55, 0]);
		k.C('soot', 0, 42, 5, 8, 10, 3); k.C('iron', 0, 42, 6.5, 6, 2, 2); k.C('flame', 0, 44, 6, 4, 5, 2);
		for (const x of [-6, 6]) { k.C('plank', x, 10, 9, 3, 6, 3); k.C('flame', x, 16, 9, 3, 3, 3); }
		for (const [x, z, m] of [[-10, 12, 'petal'], [9, 13, 'leaf'], [12, -10, 'leaf']]) k.C(m, x, 0, z, 6, 4, 5);
	});
	// three graves: rounded headstones, a wooden cross, low mounds with flowers
	P.c_gs_graves = piece(k => {
		for (const [x, h] of [[-16, 22], [0, 26], [16, 18]]) { k.C('stone', x, 0, -6, 12, h - 4, 5); k.C('stone', x, h - 4, -6, 8, 4, 5); k.C('bark', x, 0, 4, 12, 4, 16); }
		k.C('bark', 24, 0, -10, 5, 26, 5); k.C('bark', 24, 17, -10, 15, 5, 5);
		for (const [x, z, m] of [[-16, 6, 'petal'], [0, 9, 'leaf'], [16, 5, 'petal']]) k.C(m, x, 4, z, 6, 3, 5);
	});
	// a bell frame: two posts on a plank floor, a beam, the bell in stepped rings with its yoke and clapper, a pull rope
	P.c_gs_bell = piece(k => {
		k.C('plank', 0, 0, 0, 40, 4, 22); for (const x of [-16, 16]) { k.C('bark', x, 4, 0, 6, 44, 6); k.C('bark', x, 4, 0, 6, 16, 14); }
		k.C('bark', 0, 46, 0, 42, 6, 6); k.C('bark', 0, 42, 0, 10, 4, 8);
		[[10, 3], [9, 4], [8, 5], [6, 5], [4, 3]].reduce((y, [r, h]) => { oct(k, 'iron', 0, y, 0, r, h); return y + h; }, 22);
		k.C('iron', 0, 18, 0, 4, 6, 4); k.C('burlap', 0, 8, 6, 3, 34, 3);
	});
	// a standing lantern about two units tall: a stone foot, a post, the lantern on top with its frame, flame and cap
	P.c_gs_lantern = piece(k => {
		k.C('stone', 0, 0, 0, 14, 4, 14); k.C('stone', 0, 4, 0, 10, 4, 10); k.C('bark', 0, 8, 0, 6, 30, 6);
		k.C('iron', 0, 38, 0, 12, 3, 12); for (const s of [-1, 1]) for (const t of [-1, 1]) k.C('iron', s * 4.5, 41, t * 4.5, 3, 12, 3);
		k.C('flame', 0, 41, 0, 7, 11, 7); k.C('iron', 0, 53, 0, 14, 3, 14); k.C('iron', 0, 56, 0, 9, 3, 9); k.C('iron', 0, 59, 0, 4, 4, 4);
	});
	// a stone coffin: a plinth, the chest with a carved band, a lid with a ridge, a crack and a guttered candle
	P.c_gs_coffin = piece(k => {
		k.C('ledge', 0, 0, 0, 34, 4, 18); k.C('stone', 0, 4, 0, 30, 13, 14); k.C('ledge', 0, 9, 0, 31, 3, 15);
		k.C('ledge', 0, 17, 0, 34, 4, 18); k.C('stone', 0, 21, 0, 26, 3, 10); k.C('soot', 6, 17, 9, 8, 4, 1.5);
		k.C('plank', -20, 0, 8, 4, 8, 4); k.C('flame', -20, 8, 8, 3, 3, 3);
	});
	// two spare cart wheels, one leant upright, one lying flat beside it
	P.c_gs_wheels = piece(k => {
		wheel(k, -6, 14, -2, 13, 1); k.C('bark', -6, 0, -8, 6, 4, 8);
		oct(k, 'iron', 12, 0, 8, 12, 3); oct(k, 'plank', 12, 3, 8, 9, 2); k.C('bark', 12, 5, 8, 20, 2, 4); k.C('bark', 12, 5, 8, 4, 2, 20); oct(k, 'iron', 12, 5, 8, 3, 3);
	});
	// a signpost about three units tall: stones round its foot, three arrow boards pointing different ways, a cap
	P.c_gs_signpost = piece(k => {
		k.C('bark', 0, 0, 0, 6, 54, 6); k.C('bark', 0, 54, 0, 8, 3, 8);
		for (const [y, r, m] of [[44, 0, 'plank'], [36, 160, 'plank'], [28, 60, 'burlap']]) { const p = [0, y + 3, 0]; k.B(m, 3, y, -1.5, 22, 7, 3, [0, r, 0], p); k.B(m, 25, y + 1, -1.5, 4, 5, 3, [0, r, 0], p); k.B('soot', 8, y + 2, 1.5, 12, 3, 1, [0, r, 0], p); }
		for (const [x, z] of [[-6, -3], [5, -5], [6, 4], [-4, 6]]) k.C('stone', x, 0, z, 7, 5, 7);
	});
	// a bench three tiles long: thick seat, back rest on two uprights, legs, a cup and a bundle left on it
	P.c_gs_bench = piece(k => {
		k.B('plank', -22, 12, -4, 44, 4, 14); for (const x of [-20, 15]) { k.B('bark', x, 0, -3, 5, 12, 12); k.B('bark', x, 16, -5, 5, 16, 4); }
		k.B('plank', -22, 24, -6, 44, 7, 3); k.C('iron', 8, 16, 2, 5, 6, 5); k.C('burlap', -10, 16, 1, 10, 6, 8);
	});
	// casks in a cradle: three lying on two beams, their banded round ends to the front, one stood up beside, a spigot dripping
	P.c_gs_casks = piece(k => {
		for (const z of [-10, 8]) k.C('bark', -2, 0, z, 46, 5, 6);
		for (const x of [-16, -2, 12]) { vround(k, 'plank', x, 12, 0, 7, 26); for (const z of [-11, 11]) vround(k, 'iron', x, 12, z, 7.5, 3); vround(k, 'burlap', x, 12, 0, 5, 28); k.C('soot', x, 11, 14, 3, 3, 1); }
		k.C('iron', 12, 9, 15, 3, 3, 3); cask(k, 26, -4, 7, 22);
	});
	// bunting between two poles four tiles apart: a sagging line in steps, pennants of different colours hanging from it
	P.c_gs_bunting = piece(k => {
		for (const x of [-30, 30]) { k.C('bark', x, 0, 0, 6, 50, 6); k.C('stone', x, 0, 0, 10, 4, 10); }
		for (let x = -26; x <= 26; x += 8) {
			const y = 44 - Math.round(7 * (1 - (x / 30) * (x / 30))), m = ['banner', 'canvas', 'water', 'hay'][((x + 26) / 8) % 4];
			k.C('burlap', x, y, 0, 8, 3, 3); k.C(m, x, y - 7, 0, 8, 7, 2); k.C(m, x, y - 12, 0, 5, 5, 2); k.C(m, x, y - 15, 0, 3, 3, 2);
		}
	});
	// a hunter's trophy post: a post, a skull with antlers branching up and out, a hide hung below
	P.c_gs_antlers = piece(k => {
		k.C('bark', 0, 0, 0, 6, 34, 6); k.C('canvas', 0, 32, 3, 10, 9, 9); k.C('canvas', 0, 34, 9, 6, 5, 5); for (const s of [-1, 1]) k.C('soot', s * 2.5, 37, 7.5, 2, 2, 2);
		for (const s of [-1, 1]) { k.C('plank', s * 6, 40, 3, 5, 8, 5, [0, 0, -s * 22.5], [s * 4, 40, 3]); k.C('plank', s * 11, 46, 3, 5, 14, 5, [0, 0, -s * 22.5], [s * 9, 46, 3]); k.C('plank', s * 11, 52, 3, 9, 5, 5); k.C('plank', s * 17, 56, 3, 5, 9, 5, [0, 0, -s * 22.5], [s * 15, 56, 3]); }
		k.C('burlap', 0, 12, 4, 14, 16, 2);
	});
	// ---- batch 4: interior furniture, a step smaller than outdoor props (tall pieces about two units), the same part sizes
	// a shop counter two tiles wide: a plank body with battens, a thick top, a balance, a purse and a ledger on it
	P.c_gs_counter = piece(k => {
		k.B('plank', -20, 0, -6, 40, 18, 14); for (const x of [-20, -7, 6, 15]) k.B('bark', x, 0, 8, 5, 18, 2); k.B('bark', -22, 18, -8, 44, 4, 18);
		k.C('iron', 10, 22, -1, 5, 14, 5); k.C('iron', 10, 34, -1, 20, 3, 4); for (const s of [-1, 1]) { k.C('iron', 10 + s * 8, 28, -1, 3, 6, 3); oct(k, 'iron', 10 + s * 8, 26, -1, 4, 2); }
		k.C('burlap', -4, 22, 2, 7, 6, 6); k.C('hay', -4, 28, 2, 4, 2, 4); k.C('canvas', -14, 22, 0, 12, 3, 10); k.C('banner', -14, 25, 0, 11, 1, 9);
	});
	// a shelf of bottles about two units tall: posts, a back board, three shelves, stoppered bottles of different colours
	const shelf = (k, goods) => {
		for (const x of [-19, 19]) k.C('bark', x, 0, 0, 6, 48, 10); k.B('plank', -16, 0, -5, 32, 48, 3);
		for (const y of [0, 14, 28, 42]) k.B('bark', -19, y, -5, 38, 4, 10);
		goods.forEach(([x, i, f]) => f(x, 4 + i * 14));
	};
	P.c_gs_shelf_bottles = piece(k => shelf(k, [-11, -3, 5, 12].flatMap((x, n) => [0, 1, 2].map(i => [x, i, (x, y) => {
		const m = ['water', 'leaf', 'banner', 'hay'][(n + i) % 4], h = 7 + ((n + i) % 3) * 2; k.C(m, x, y, 1, 7, h, 7); k.C(m, x, y + h, 1, 5, 3, 5); k.C('plank', x, y + h + 3, 1, 5, 2, 5);
	}]))));
	// a shelf of goods: small crates, sacks, folded cloth, cheeses
	P.c_gs_shelf_goods = piece(k => shelf(k, [
		[-9, 0, (x, y) => { k.C('plank', x, y, 0, 14, 10, 9); k.C('bark', x, y + 10, 0, 15, 2, 10); }], [8, 0, (x, y) => { k.C('burlap', x, y, 1, 12, 9, 8); k.C('hay', x, y + 9, 1, 6, 2, 5); }],
		[-8, 1, (x, y) => ['banner', 'canvas', 'banner'].forEach((m, j) => k.C(m, x, y + j * 3, 1, 14, 3, 8))], [8, 1, (x, y) => { oct(k, 'hay', x, y, 1, 5, 4); oct(k, 'hay', x, y + 4, 1, 4, 4); }],
		[-6, 2, (x, y) => { k.C('canvas', x, y, 1, 18, 4, 8); k.C('stripe', x, y + 4, 1, 16, 3, 7); }], [10, 2, (x, y) => k.C('burlap', x, y, 1, 9, 8, 8)],
	]));
	// a table with benches, two tiles by two: a thick top on trestles, a bench each side, bread, bowls and a candle on it
	P.c_gs_table = piece(k => {
		k.B('plank', -20, 16, -12, 40, 4, 24); for (const x of [-16, 12]) { k.B('bark', x, 0, -9, 5, 16, 18); k.B('bark', x - 1, 0, -10, 7, 4, 20); }
		for (const z of [-22, 14]) { k.B('plank', -20, 9, z, 40, 3, 8); for (const x of [-17, 13]) k.B('bark', x, 0, z + 1, 5, 9, 6); }
		k.C('hay', -10, 20, -2, 9, 5, 6); for (const [x, z] of [[2, -5], [10, 4]]) { oct(k, 'iron', x, 20, z, 4, 3); oct(k, 'burlap', x, 22, z, 3, 1); }
		k.C('plank', 0, 20, 6, 4, 6, 4); k.C('flame', 0, 26, 6, 3, 3, 3);
	});
	// a bed, two tiles by three: corner posts, head and foot boards, the mattress, a blanket over its lower half, a pillow
	P.c_gs_bed = piece(k => {
		k.B('bark', -13, 0, -20, 26, 8, 40); k.B('canvas', -12, 8, -19, 24, 5, 38); k.B('banner', -13, 10, -2, 26, 5, 20); k.B('stripe', -13, 14, -2, 26, 2, 4);
		k.C('hay', 0, 13, -14, 16, 5, 9);
		k.B('bark', -13, 0, -22, 26, 24, 5); k.B('bark', -13, 0, 18, 26, 14, 5);
		for (const x of [-15, 11]) { k.B('bark', x, 0, -23, 6, 30, 6); k.B('bark', x, 0, 17, 6, 18, 6); }
	});
	// a chest: a plank body, a domed lid in two steps, iron bands and a lock
	P.c_gs_chest = piece(k => {
		k.C('plank', 0, 0, 0, 26, 14, 16); k.C('bark', 0, 14, 0, 28, 4, 18); k.C('bark', 0, 18, 0, 24, 3, 14);
		for (const x of [-8, 8]) k.C('iron', x, 0, 0, 4, 21, 19); k.C('iron', 0, 10, 9, 6, 7, 3); k.C('soot', 0, 11, 10.5, 2, 3, 1);
	});
	// a hearth about two units tall: stone back and cheeks, a mantel shelf with things on it, the hood and chimney, a fire with
	// logs and a hanging pot, a poker leant beside
	P.c_gs_hearth = piece(k => {
		k.B('stone', -22, 0, -12, 44, 40, 8); for (const x of [-22, 14]) k.B('stone', x, 0, -6, 8, 24, 12); k.B('stone', -24, 24, -8, 48, 5, 16);
		k.B('stone', -18, 29, -10, 36, 14, 10); k.B('stone', -10, 43, -12, 20, 30, 8);
		k.C('soot', 0, 0, -3.5, 26, 22, 1.5); for (const z of [-1, 3]) xround(k, 'bark', 0, 3, z, 3, 22); k.C('flame', 0, 4, 1, 16, 8, 6); k.C('hay', 0, 12, 1, 6, 6, 4);
		k.C('iron', 0, 14, 1, 3, 10, 3); oct(k, 'iron', 0, 8, 1, 6, 7);
		k.C('iron', -10, 29, 2, 6, 6, 5); k.C('plank', 9, 29, 2, 5, 8, 5); k.C('flame', 9, 37, 2, 3, 3, 3);
		k.C('iron', 26, 0, 2, 4, 26, 4, [0, 0, 11.25], [26, 0, 2]);
	});
	// grain sacks: five tied sacks heaped, one split with its grain spilled, a wooden scoop in the grain
	P.c_gs_sacks = piece(k => {
		for (const [x, y, z, w, h] of [[-10, 0, -4, 14, 16], [6, 0, -6, 13, 15], [-2, 0, 8, 12, 12], [-4, 16, -4, 12, 11], [8, 15, -5, 10, 9]]) { k.C('burlap', x, y, z, w, h, w - 2); k.C('hay', x, y + h, z, 6, 3, 5); }
		k.C('burlap', 16, 0, 10, 12, 7, 11); k.C('hay', 20, 0, 14, 14, 4, 12); k.C('hay', 22, 4, 15, 8, 3, 7); k.C('plank', 24, 4, 15, 9, 3, 5, [0, 22.5, 0]);
	});
	// a tile of standing wheat, ripe (owner 2026-12-31 town remakes): four drill rows of tufted stalks on bare earth, ears
	// bowing over the tops; laid edge to edge it reads as a golden field, not a tiled roof (zero = the ground, tile middle)
	P.c_gs_wheat = piece(k => {
		k.B('burlap', -8, 0, -8, 16, 1, 16);
		for (const z of [-7, -3, 1, 5]) { k.B('blade', -8, 1, z, 16, 9, 2); for (let x = -7 + ((z >> 2) & 1) * 2; x < 8; x += 4) { const y = 7 + ((x * 3 + z * 5) & 3); k.B('hay', x - 1, y, z - 0.5, 2, 3, 3); } }
	});
	// the water sawmill (owner 2026-12-31 town remakes: hero of the Woodcutters' Market, at game scale): an open timber hall six
	// tiles long on a stone plinth, its roof on posts, a log on the saw carriage running through the frame saw, sawn boards
	// stacked at the east end; on the west end an overshot wheel turning in the race, fed by a flume on trestles from the north
	// (zero = the plot, tile middle; the hall spans x -48..48, z -32..32, the wheel x -60..-48, the flume runs to z -80)
	P.c_gs_sawmill = piece(k => {
		k.B('stone', -48, 0, -32, 96, 10, 64); k.B('plank', -48, 10, -32, 96, 2, 64);
		for (const x of [-46, -22, 2, 26, 46]) for (const z of [-30, 30]) k.C('bark', x, 12, z, 4, 34, 4);
		for (const z of [-30, 30]) k.B('bark', -48, 44, z - 2, 96, 3, 4);
		k.B('plank', -48, 12, -32, 96, 14, 3); k.B('plank', 44, 12, -32, 3, 14, 64);
		for (let i = 0; i < 10; i++) { const w = 76 - i * 8; k.B(i % 2 ? 'bark' : 'soot', -54, 46 + i * 4, -w / 2, 108, 4, w); }
		k.B('bark', -54, 86, -2, 108, 3, 4);
		for (let i = 0; i < 9; i++) { const w = 60 - i * 7; for (const x of [-48, 45]) k.B('plank', x, 47 + i * 4, -w / 2, 3, 4, w); }
		for (const z of [-5, 3]) k.B('iron', -42, 12, z, 84, 2, 2);
		k.C('bark', -6, 14, 0, 62, 9, 9); k.C('plank', 25, 15, 0, 1, 7, 7); k.C('plank', -37, 15, 0, 1, 7, 7);
		for (const z of [-12, 12]) k.C('bark', 10, 12, z, 3, 32, 3);
		k.C('bark', 10, 42, 0, 3, 3, 28); k.C('iron', 10, 23, 0, 1, 19, 2); k.C('bark', 10, 38, 0, 5, 4, 26);
		for (let i = 0; i < 5; i++) k.B(i % 2 ? 'bark' : 'plank', 28, 12 + i * 3, -26 + (i % 2), 14, 3, 12);
		for (let i = 0; i < 4; i++) k.B(i % 2 ? 'plank' : 'bark', 28, 12 + i * 3, 12 - (i % 2), 14, 3, 14);
		const cy = 30, r = 26;
		for (let a = 0; a < 20; a++) { const t = a * Math.PI / 10; k.C('plank', -54, cy + r * Math.sin(t) - 3, r * Math.cos(t), 10, 6, 6); k.C('bark', -54, cy + (r - 6) * Math.sin(t) - 2, (r - 6) * Math.cos(t), 8, 4, 4); }
		k.C('bark', -54, cy - r + 3, 0, 4, 2 * r - 6, 4); k.C('bark', -54, cy - 2, 0, 4, 4, 2 * r - 6); k.C('iron', -49, cy - 3, 0, 10, 6, 6);
		k.B('plank', -61, 57, -80, 14, 3, 76); k.B('plank', -61, 60, -80, 2, 5, 76); k.B('plank', -49, 60, -80, 2, 5, 76); k.B('water', -59, 60, -80, 10, 3, 76);
		for (const z of [-74, -50, -26]) { k.C('bark', -60, 0, z, 3, 57, 3); k.C('bark', -48, 0, z, 3, 57, 3); k.C('bark', -54, 30, z, 14, 3, 3); }
		k.C('foam', -54, 52, -4, 10, 8, 6); k.C('foam', -54, 4, 8, 14, 6, 14);
	});
	// a felled trunk floating in the log pond, two tiles long: bark round, cut ends pale, a branch stub, ripples at its sides
	// (zero = the water's surface, tile middle)
	P.c_gs_floatlog = piece(k => {
		k.C('soot', 0, -3, 0, 30, 6, 6); k.C('char', 0, -1, 0, 28, 3, 8); k.C('plank', 15, -2, 0, 1, 4, 4); k.C('plank', -15, -2, 0, 1, 4, 4);
		k.C('bark', 4, 2, 3, 2, 2, 4); k.C('foam', -8, -1, 5, 10, 1, 2); k.C('foam', 6, -1, -5, 12, 1, 2);
	});
	// the ledge gate tower (owner 2026-12-31 town remakes: hero of the Gate Ledge, at game scale): a square stone tower four tiles
	// wide over a two-tile arched passage the road runs through, the portcullis raised in its groove, arrow slits, a string course,
	// a battlemented top with a red pyramid roof and a banner, and a timber hoarding hung out over the drop on its east face
	// (zero = the road, tile middle; the passage runs along z)
	P.c_gs_gatetower = piece(k => {
		k.B('stone', -32, 0, -24, 16, 64, 48); k.B('stone', 16, 0, -24, 16, 64, 48); k.B('stone', -16, 40, -24, 32, 24, 48);
		for (const x of [-16, 12]) k.B('stone', x, 34, -24, 4, 6, 48);
		k.B('stone', -34, 0, -26, 4, 8, 52); k.B('stone', 30, 0, -26, 4, 8, 52);
		for (let x = -12; x <= 12; x += 6) k.C('iron', x, 30, -21, 2, 10, 2);
		k.C('iron', 0, 30, -21, 28, 2, 2);
		k.B('ledge', -33, 44, -25, 66, 3, 50);
		for (const z of [-25, 24]) for (const x of [-24, 24]) k.C('soot', x, 50, z, 3, 9, 1);
		for (const z of [-25, 24]) k.C('soot', 0, 52, z, 4, 6, 1);
		k.B('stone', -34, 64, -26, 68, 4, 52);
		for (let x = -34; x < 34; x += 9) for (const z of [-26, 23]) k.B('stone', x, 68, z, 5, 6, 3);
		for (let z = -26; z < 26; z += 9) for (const x of [-34, 31]) k.B('stone', x, 68, z, 3, 6, 5);
		for (let i = 0; i < 7; i++) { const w = 52 - i * 7; k.C('roof', 0, 68 + i * 5, 0, w, 5, w - 10); }
		k.C('bark', 0, 103, 0, 2, 14, 2); k.B('banner', 1, 110, -1, 10, 6, 1);
		k.B('plank', 32, 48, -18, 9, 12, 36); k.B('roof', 31, 60, -20, 11, 3, 40);
		for (const z of [-16, 0, 16]) k.C('bark', 36, 42, z, 2, 6, 2);
		for (const x of [-19, 19]) { k.C('iron', x, 30, -27, 2, 4, 2); k.C('flame', x, 34, -27, 2, 2, 2); }
	});
	// a flock of four sheep standing in a fold, two tiles square (owner 2026-12-31 town remakes: the Shepherds' Fair had no
	// sheep): woolly bodies, a darker fleece top so the light does not wash them to paper, black faces and legs, one grazing
	// (zero = the ground, tile middle)
	P.c_gs_flock = piece(k => {
		const sheep = (x, z, dir, graze) => {
			const [bx, bz] = dir ? [14, 10] : [10, 14], f = dir ? [x + 9, z] : [x, z + 9];
			for (const [lx, lz] of [[-1, -1], [1, -1], [-1, 1], [1, 1]]) k.C('soot', x + lx * (bx / 2 - 2), 0, z + lz * (bz / 2 - 2), 2, 4, 2);
			k.C('canvas', x, 5, z, bx - 2, 6, bz - 2); k.C('canvas', x, 4, z, bx - 4, 8, bz); k.C('canvas', x, 4, z, bx, 8, bz - 4);
			for (const t of [-3, 0, 3]) k.C('burlap', x + (dir ? t : 0), 12, z + (dir ? 0 : t), 4, 2, 4);
			const g = [x + (f[0] - x) * 1.15, z + (f[1] - z) * 1.15];
			k.C('soot', g[0], graze ? 1 : 7, g[1], 6, 6, 6); k.C('soot', g[0], graze ? 6 : 12, g[1], dir ? 3 : 9, 2, dir ? 9 : 3); k.C('soot', f[0], graze ? 6 : 11, f[1], dir ? 2 : 7, 1, dir ? 7 : 2);
		};
		sheep(-8, -7, 0, false); sheep(7, -6, 1, true); sheep(-6, 8, 1, false); sheep(8, 7, 0, true);
	});
	// a ruined curtain wall, four tiles long (owner 2026-12-31 town remakes: the Robbers' Market held inside the old keep's
	// broken walls): thick stone with one tall arched bay a stall can stand under, the top broken away in steps from a high end
	// to a low one, ivy down the face, fallen blocks at the foot (zero = the ground, tile middle; the wall runs along x)
	P.c_gs_ruinwall = piece(k => {
		const tops = [[-32, 76], [-24, 70], [-16, 62], [-8, 58], [0, 50], [8, 46], [16, 38], [24, 30]];
		for (const [x, h] of tops) {
			const inArch = x >= -16 && x < 16;
			if (inArch) k.B('stone', x, 42, -6, 8, h - 42, 12); else k.B('stone', x, 0, -6, 8, h, 12);
		}
		for (const [x, y] of [[-16, 34], [-16, 38], [12, 34], [12, 38], [-12, 40], [8, 40]]) k.B('stone', x, y, -6, 4, 4, 12);
		k.B('ledge', -34, 0, -8, 18, 4, 16); k.B('ledge', 16, 0, -8, 18, 4, 16);
		for (const [x, y, h] of [[-27, 30, 40], [-20, 20, 30], [21, 4, 22], [-30, 40, 30]]) k.B('moss', x, y, -7, 3, h, 1);
		for (const [x, y, h] of [[-22, 26, 36], [26, 6, 20]]) k.B('moss', x, y, 6, 3, h, 1);
		for (const [x, z, w] of [[30, 10, 8], [36, 4, 6], [-36, -10, 7], [22, 12, 5]]) { k.C('stone', x, 0, z, w, w - 2, w); k.C('moss', x, w - 2, z, w - 2, 1, w - 2); }
		k.C('stone', 33, 6, 9, 5, 4, 5);
	});
	// the abbey church (owner 2026-12-31 town remakes: hero of the Cloister Market, at game scale): a nave eight tiles long and
	// four wide under a steep red roof, stepped buttresses between tall lancet windows, the west front with its door, a rose
	// window and a gable cross, a bell-cote on the ridge at the east end (zero = the ground, tile middle; the nave runs along x,
	// the west front at -x)
	P.c_gs_abbey = piece(k => {
		k.B('stone', -64, 0, -30, 128, 4, 60); k.B('stone', -62, 4, -28, 124, 52, 56);
		k.B('ledge', -63, 30, -29, 126, 2, 58); k.B('ledge', -63, 54, -29, 126, 3, 58);
		for (let x = -48; x <= 48; x += 24) for (const z of [-30, 26]) { k.B('stone', x - 3, 4, z, 6, 40, 4); k.B('stone', x - 2, 44, z + (z < 0 ? 1 : 0), 4, 8, 3); }
		for (let x = -36; x <= 36; x += 24) for (const z of [-29, 28]) { k.C('soot', x, 14, z, 6, 32, 1); k.C('soot', x, 46, z, 4, 3, 1); k.C('stone', x, 28, z, 6, 2, 1); }
		for (let i = 0; i < 11; i++) { const w = 64 - i * 6; k.B('roof', -66, 57 + i * 5, -w / 2, 132, 5, w); }
		k.B('stone', -66, 112, -2, 132, 3, 4);
		for (let i = 0; i < 10; i++) { const w = 54 - i * 5.5; k.B('stone', -64, 57 + i * 5, -w / 2, 3, 5, w); k.B('stone', 61, 57 + i * 5, -w / 2, 3, 5, w); }
		k.C('soot', -64, 4, 0, 1, 22, 12); k.C('plank', -64.5, 4, 0, 1, 20, 10); k.B('stone', -65, 26, -8, 2, 3, 16);
		k.C('soot', -64, 62, 0, 1, 14, 14); k.C('stone', -64.5, 68, 0, 1, 2, 14); k.C('stone', -64.5, 62, 0, 1, 14, 2);
		k.C('stone', -66, 113, 0, 2, 10, 2); k.C('stone', -66, 119, 0, 2, 2, 8);
		k.C('stone', 50, 112, 0, 12, 16, 10); k.C('soot', 50, 116, 0, 13, 7, 4); k.C('iron', 50, 116, 0, 4, 5, 4); k.C('roof', 50, 128, 0, 14, 3, 12); k.C('roof', 50, 131, 0, 8, 3, 6);
		for (const x of [-64, 61]) for (const z of [-30, 26]) k.B('stone', x, 0, z, 4, 58, 4);
	});
	// a cloister bay at game scale (owner 2026-12-31: the Cloister Market's arcade "too small, increase its height and thickness
	// of column"): one tile wide, a thick square pier with a moulded base and capital on its west side (the next bay's pier closes
	// the east), a stepped round arch, the wall over it to a string course, a lean-to red roof back over the walk (zero = the garth)
	P.c_gs_arcade = piece(k => {
		k.B('soot', -8, 0, -8, 16, 54, 1);
		k.B('stone', -10, 0, 0, 6, 4, 8); k.B('stone', -9.5, 4, 0.5, 5, 40, 7); k.B('ledge', -10.5, 44, -0.5, 7, 3, 9);
		for (const [x, y, w] of [[-4.5, 47, 3], [5.5, 47, 2.5], [-4.5, 51, 2], [6, 51, 2]]) k.B('stone', x, y, 0.5, w, 4, 7);
		k.B('stone', -8, 55, 0.5, 16, 7, 7); k.B('ledge', -8.5, 62, -0.5, 17, 3, 9);
		for (let i = 0; i < 5; i++) k.B('roof', -8.5, 65 + i * 3, -10 + 0, 17, 3, 19 - i * 3.6);
	});
	// a charcoal clamp (owner 2027-01-01 campfire remakes, hero of the Charcoal Burners): a domed stack of billets under turf and earth,
	// four tiles across, a smoking vent at the crown, one side opened where the burner draws the charcoal, a ladder and rake
	// against it, billets leant round the foot (zero = the plot, tile middle)
	P.c_gs_clamp = piece(k => {
		for (let i = 0; i < 8; i++) { const w = 60 - i * 7 - (i > 4 ? (i - 4) * 3 : 0); k.C(i % 3 == 1 ? 'moss' : 'earth', 0, i * 4, 0, w, 4, w - 4); }
		for (const [x, z, w] of [[-14, -10, 12], [12, 8, 14], [6, -16, 10], [-18, 10, 9]]) k.C('grasscap', x, 14 + (w % 3), z, w, 2, w - 2);
		k.C('char', 0, 32, 0, 8, 3, 8); k.C('soot', 0, 35, 0, 5, 6, 5); k.C('char', 0, 41, 0, 3, 3, 3);
		k.C('char', 0, 0, 27, 22, 12, 6); for (let x = -9; x <= 9; x += 4) k.C('bark', x, 12, 28, 3, 6, 4);
		for (let i = 0; i < 14; i++) { const a = i * Math.PI / 7 + 0.3; if (Math.abs(Math.sin(a) - 1) < 0.25) continue;
			k.C('bark', Math.round(Math.cos(a) * 31), 0, Math.round(Math.sin(a) * 29), 4, 10 + (i % 3) * 3, 4, [0, 0, (i % 2 ? 10 : -10)]); }
		k.C('plank', -26, 0, -6, 3, 34, 3, [0, 0, 24]); k.C('plank', -20, 0, -6, 3, 34, 3, [0, 0, 24]);
		for (let y = 4; y < 30; y += 6) k.C('plank', -23 + y * 0.44, y, -6, 8, 2, 2);
		k.C('bark', 30, 0, 14, 2, 30, 2, [0, 0, -16]); k.C('iron', 34, 28, 14, 8, 2, 5);
		for (const [x, z] of [[-30, 22], [26, 24]]) { k.C('char', x, 0, z, 8, 3, 7); k.C('burlap', x, 3, z, 6, 5, 5); }
	});
	// a river ferry (owner 2027-01-01 campfire remakes, hero of the Ferry Landing): a plank raft on two log pontoons, four tiles by
	// three, side rails, a windlass on the deck working the ferry rope that runs out fore and aft, a cart's load of crates and a
	// lantern post (zero = the water's surface, tile middle)
	P.c_gs_ferry = piece(k => {
		for (const z of [-16, 16]) { k.C('bark', 0, -6, z, 68, 7, 9); k.C('bark', 35, -5, z, 4, 5, 7); k.C('bark', -35, -5, z, 4, 5, 7); }
		for (let x = -30; x < 32; x += 6) k.C('plank', x + 2.5, 1, 0, 5.5, 3, 46);
		for (const z of [-22, 22]) { k.C('plank', 0, 11, z, 64, 2, 2); for (const x of [-30, -15, 0, 15, 30]) k.C('bark', x, 4, z, 3, 9, 3); }
		for (const x of [-6, 6]) k.C('bark', x, 4, -12, 3, 14, 3); k.C('iron', 0, 14, -12, 16, 3, 3); xround(k, 'burlap', 0, 14, -12, 6, 10);
		k.C('plank', 8, 12, -12, 2, 8, 2, [45, 0, 0]);
		k.C('burlap', 0, 15, -12, 130, 1, 1);
		for (const [x, z, w] of [[-18, 6, 9], [-9, 9, 8], [-14, 12, 7]]) k.C('plank', x, 4 + (w == 7 ? 8 : 0), z, w, w == 7 ? 7 : 8, w);
		k.C('burlap', 14, 4, 8, 9, 6, 7); k.C('burlap', 21, 4, 10, 7, 5, 6);
		k.C('bark', 28, 4, -18, 3, 26, 3); k.C('bark', 25, 28, -18, 8, 2, 2); k.C('iron', 22, 22, -18, 4, 6, 4); k.C('flame', 22, 23, -18, 2, 3, 2);
	});
	// a trebuchet at game scale (owner 2027-01-01: the old one read as a pole): a long base frame on staddle stones, an A-frame each
	// side meeting at the axle, a long throwing arm cocked up at the back, the iron-banded counterweight box hanging at the short end,
	// the sling hanging from the long end to its pouch and stone, the windlass at the rear, shot piled by the base
	P.c_gs_trebuchet = piece(k => {
		for (const x of [-18, 18]) { k.C('bark', x, 4, 0, 7, 7, 100); for (const z of [-44, 0, 44]) k.C('rock', x, 0, z, 10, 4, 10); }
		for (const z of [-44, -16, 16, 44]) k.C('bark', 0, 4, z, 44, 6, 7);
		for (const x of [-18, 18]) {
			k.C('bark', x, 10, -28, 7, 92, 7, [17, 0, 0], [x, 10, -28]); k.C('bark', x, 10, 28, 7, 92, 7, [-17, 0, 0], [x, 10, 28]);
			k.C('bark', x, 44, 0, 6, 6, 38);
		}
		xround(k, 'iron', 0, 96, 0, 4, 48); xround(k, 'bark', 0, 96, 0, 6, 10);
		k.C('plank', 0, 93, -20, 8, 8, 128, [26, 0, 0], [0, 97, 0]);
		for (const z of [-60, -30]) k.C('iron', 0, 93, z, 9, 9, 3, [26, 0, 0], [0, 97, 0]);
		k.C('plank', 0, 46, 38, 30, 28, 26); for (const y of [50, 66]) k.C('iron', 0, y, 38, 31, 3, 27);
		k.C('rock', 0, 74, 38, 22, 4, 18); for (const x of [-9, 9]) k.C('iron', x, 74, 38, 2, 14, 2);
		k.C('burlap', 0, 20, -74, 2, 108, 2); k.C('burlap', 0, 12, -74, 10, 8, 10); k.C('rock', 0, 18, -74, 7, 6, 7);
		xround(k, 'bark', 0, 20, 52, 5, 40); for (const x of [-22, 22]) { xround(k, 'plank', x, 20, 52, 12, 4); xround(k, 'iron', x, 20, 52, 4, 5); }
		for (const [x, z] of [[-30, -30], [-34, -20], [-28, -22], [-31, -25]]) k.C('rock', x, 0, z, 8, 7, 8);
		k.C('rock', -31, 7, -25, 7, 6, 7);
	});
	// a catapult at game scale: a wheeled base frame, the twisted-rope bundle across it, a throwing arm with its bucket resting
	// against the padded crossbar of the upright frame, the windlass at the back
	P.c_gs_catapult = piece(k => {
		for (const x of [-12, 12]) k.C('bark', x, 8, 0, 5, 6, 46);
		for (const z of [-20, 20]) k.C('bark', 0, 8, z, 30, 5, 5);
		for (const s of [-1, 1]) for (const z of [-15, 15]) { xround(k, 'plank', s * 17, 9, z, 9, 4); xround(k, 'iron', s * 18, 9, z, 3, 4); }
		for (const x of [-10, 10]) k.C('bark', x, 13, -6, 5, 30, 5);
		k.C('bark', 0, 40, -6, 26, 5, 6); k.C('burlap', 0, 39, -8.5, 14, 7, 3);
		xround(k, 'burlap', 0, 17, 10, 6, 22);
		k.C('bark', 0, 14, -10, 5, 5, 44, [48, 0, 0], [0, 17, 10]);
		k.C('plank', 0, 44, -20, 12, 6, 12); k.C('rock', 0, 50, -20, 7, 5, 7);
		xround(k, 'bark', 0, 14, 20, 3, 26); for (const s of [-1, 1]) k.C('bark', s * 14, 8, 20, 3, 14, 3);
	});
	// a burnt house at game scale (owner 2027-01-01: a country at war): the stone footing and the broken, smoke-black walls of a house
	// the size of the low house, its back gable still standing to the peak, the chimney stack whole, a few charred rafters still
	// leaning from the gable to the front wall, the ridge beam fallen across, the roof burnt through onto the floor in char and
	// fallen tiles, the door gone, scorch streaks over every window, rubble spilled outside
	const burntHouse = k => {
		const hw = 32, hd = 28, t = 5;
		k.B('soot', -hw, -2, -hd, 64, 3, 56);                                                // the burnt floor
		k.B('stone', -hw, -2, -hd, 64, 14, t); k.B('stone', -hw, -2, hd - t, 22, 14, t); k.B('stone', -hw + 38, -2, hd - t, 26, 14, t);
		k.B('stone', -hw, -2, -hd, t, 14, 56); k.B('stone', hw - t, -2, -hd, t, 14, 56);
		k.B('plaster', -hw, 12, -hd, 64, 38, t);                                             // the back wall, whole, and its gable
		for (let i = 0; i < 6; i++) k.B('plaster', -hw + 4 + i * 5, 50 + i * 5, -hd, 56 - i * 10, 5, t);
		for (const x of [-20, 4]) { k.C('char', x, 16, -hd - 0.5, 10, 14, 1.5); k.C('soot', x, 30, -hd - 0.6, 12, 16, 1.5); }
		k.B('plaster', -hw, 12, hd - t, 22, 30, t); k.B('plaster', -hw, 42, hd - t, 12, 8, t);   // the front wall, broken, the door gone
		k.B('plaster', -hw + 38, 12, hd - t, 26, 18, t); k.B('plaster', hw - 10, 30, hd - t, 10, 10, t);
		k.C('soot', -hw + 11, 22, hd + 0.5, 12, 20, 1.5); k.C('char', 8, 12, hd - 2, 10, 4, 4);
		k.B('plaster', -hw, 12, -hd, t, 34, 30); k.B('plaster', -hw, 12, -hd + 30, t, 14, 26);  // the sides, fallen in steps
		k.B('plaster', hw - t, 12, -hd, t, 26, 20); k.B('plaster', hw - t, 12, -hd + 20, t, 8, 36);
		k.C('soot', -hw - 0.5, 28, -8, 1.5, 18, 12); k.C('soot', hw + 0.5, 18, -10, 1.5, 12, 14);
		k.B('stone', hw - 14, -2, -hd - 4, 12, 96, 12); k.B('soot', hw - 13, 94, -hd - 3, 10, 3, 10);   // the chimney stack
		for (const [x, L] of [[-18, 38], [-4, 26], [14, 34]]) k.C('soot', x, 70, -hd + L / 2, 5, 5, L, [28, 0, 0], [x, 72, -hd]);   // charred rafters still sloping from the gable, broken short
		k.C('soot', 2, 1, 2, 6, 6, 50, [0, 35, 0], [2, 1, 2]);                                   // the ridge beam, fallen across the floor
		for (const [x, z, w, d, r] of [[-14, 8, 22, 14, 10], [12, -8, 18, 18, -15], [-2, -14, 26, 10, 5], [16, 14, 14, 12, 30]]) {
			k.C('char', x, 1, z, w, 4, d, [0, r, 0], [x, 1, z]);                                 // the roof, burnt through onto the floor
		}
		k.C('roof', -16, 4, -10, 16, 3, 12, [0, 20, 8], [-16, 4, -10]); k.C('roof', 10, 4, 10, 12, 3, 10, [0, -15, -6], [10, 4, 10]);
		for (const [x, z, r] of [[-34, 22, 5], [-28, 32, 4], [30, 30, 5], [36, 20, 4], [24, 34, 3], [-36, -10, 4]]) k.C('rock', x, -2, z, r * 2, r + 2, r * 2);
		k.C('plank', -24, 0, 34, 20, 3, 6, [0, 25, 0], [-24, 0, 34]);                            // the door, thrown down outside
	};
	P.c_gs_house_burnt = piece(burntHouse);
	// the same burnt house at the old village houses' size (3.4 tiles): built at 0.7 of the size, no part under 4 texels thick
	P.c_house_burnt = piece(k => {
		const f = 0.7, t = v => Math.max(4, v * f);
		burntHouse({
			B: (m, x, y, z, w, h, d) => k.B(m, x * f, y * f, z * f, t(w), t(h), t(d)),
			C: (m, x, y, z, w, h, d, r, pv) => k.C(m, x * f, y * f, z * f, w < 3 ? w : t(w), h < 3 ? h : t(h), d < 3 ? d : t(d), r, pv && pv.map(v => v * f)),
		});
	});
	// the butter cross (owner 2026-12-31 town remakes: hero of the Market Cross, at game scale): three stone steps four tiles
	// square, eight stone posts carrying a timber ring beam and a hipped red roof with a lantern and its cross; under it the old
	// market cross on its socket stone, sacks and a bench round the posts (zero = the plot, tile middle)
	P.c_gs_buttercross = piece(k => {
		for (const [w, y] of [[62, 0], [54, 4], [46, 8]]) k.B('stone', -w / 2, y, -w / 2, w, 4, w);
		for (const [x, z] of [[-20, -20], [0, -20], [20, -20], [-20, 0], [20, 0], [-20, 20], [0, 20], [20, 20]]) {
			k.C('stone', x, 12, z, 6, 3, 6); k.C('stone', x, 15, z, 4, 24, 4); k.C('stone', x, 39, z, 6, 2, 6);
		}
		for (const s of [-1, 1]) { k.B('plank', -24, 41, s * 21 - 2, 48, 4, 4); k.B('plank', s * 21 - 2, 41, -24, 4, 4, 48); }
		for (let i = 0; i < 7; i++) { const w = 60 - i * 8; k.B('roof', -w / 2, 45 + i * 4, -w / 2, w, 4, w); }
		k.C('plank', 0, 73, 0, 8, 6, 8); k.C('roof', 0, 79, 0, 10, 3, 10); k.C('roof', 0, 82, 0, 6, 2, 6);
		k.C('stone', 0, 84, 0, 2, 12, 2); k.C('stone', 0, 91, 0, 8, 2, 2);
		k.C('stone', 0, 12, 0, 12, 5, 12); k.C('stone', 0, 17, 0, 5, 18, 5); k.C('stone', 0, 30, 0, 12, 3, 3); k.C('stone', 0, 35, 0, 4, 4, 4);
		for (const [x, z, w, h] of [[-14, -12, 7, 8], [-12, -6, 6, 6], [13, 12, 7, 7]]) { k.C('burlap', x, 12, z, w, h, w - 1); k.C('hay', x, 12 + h, z, 4, 2, 3); }
		k.B('plank', 8, 15, -17, 12, 2, 4); k.B('bark', 9, 12, -16, 2, 3, 2); k.B('bark', 17, 12, -16, 2, 3, 2);
	});
	// a smith's anvil on a stump: the waist, the face and its horn, a hammer and tongs on it, a quench bucket
	P.c_gs_anvil = piece(k => {
		oct(k, 'bark', 0, 0, 0, 9, 13); k.C('iron', 0, 13, 0, 10, 8, 8); k.C('iron', 0, 21, 0, 24, 6, 11); k.C('iron', 15, 22, 0, 8, 4, 6); k.C('iron', -14, 21, 0, 4, 5, 8);
		k.C('bark', 2, 27, -2, 14, 5, 5, [0, 22.5, 0]); k.C('iron', 8, 27, 1, 6, 5, 7, [0, 22.5, 0]); k.C('iron', -6, 27, 3, 12, 3, 5, [0, -22.5, 0]);
		oct(k, 'plank', 18, 0, 12, 6, 10); oct(k, 'water', 18, 10, 12, 5, 1); for (const y of [2, 7]) oct(k, 'iron', 18, y, 12, 6.5, 2);
	});
	// ---- the game-scale house set (owner 2026-12-31: "new house set based on the original"): the village houses of
	// village_1 redrawn at the cottage's size and part sizes. Zero = the plot; storeys 30 texels; five tiles wide.
	const gsHouse = o => piece(k => {
		const W = o.W || 80, D = o.D || 64, hw = W / 2, hd = D / 2, n = o.n || 2, dx = o.door || 0;
		const T = n === 1 ? 30 : 31 + 30 * (n - 1);
		if (o.base === 'plaster') {                                                  // timber and plaster from a stone plinth
			k.B('stone', -hw, -8, -hd, W, 14, D); k.B('plaster', -hw + 1, 6, -hd + 1, W - 2, 24, D - 2);
			for (const x of [-hw, -2, hw - 4]) for (const z of [hd - 3, -hd - 1]) k.B('bark', x, 6, z, 4, 24, 4);
			for (const x of [-hw - 1, hw - 3]) k.B('bark', x, 6, -2, 4, 24, 4);
			k.B('bark', -hw - 0.5, 27, -hd - 0.5, W + 1, 3, D + 1);
		} else k.B('stone', -hw, -8, -hd, W, 38, D);
		if (n > 1) k.B('stone', -hw - 1, 28, -hd - 1, W + 2, 3, D + 2);
		for (let i = 1; i < n; i++) {                                                // jettied upper floors
			const y = 31 + 30 * (i - 1);
			k.B('plaster', -hw + 1, y, -hd - 2, W - 2, 30, D + 4);
			for (const h of [0, 14, 27]) k.B('bark', -hw, y + h, -hd - 3, W, 3, D + 6);
			for (const x of [-hw, -21, -2, 17, hw - 4]) for (const z of [hd - 1, -hd - 3]) k.B('bark', x, y, z, 4, 30, 4);
			for (const x of [-hw - 1, hw - 3]) for (const z of [-12, 10]) k.B('bark', x, y, z, 4, 30, 4);
			for (const x of [-30.5, 7.5, 26.5]) { win(k, x, y + 16, hd + 1.5); win(k, -x, y + 16, -hd - 1.5); }
			for (const s of [-1, 1]) for (const z of [-23, 1, 24]) winX(k, s * (hw + 1.5), z, y + 16, s, 8);
		}
		// the door, its lintel and step; ground windows on all four sides
		k.C('soot', dx, 0, hd + 0.5, 18, 31, 1.5); k.C('plank', dx, 0, hd + 0.5, 14, 28, 2);
		k.C('bark', dx, 28, hd + 1, 20, 4, 3); k.C('iron', dx + 5, 13, hd + 2, 2, 2, 1); k.C('stone', dx, -1, hd + 2, 20, 2, 5);
		for (const x of o.shop ? [] : [-28, -6, 18, 28].filter(x => Math.abs(x - dx) > 18 && Math.abs(x) < hw - 6)) win(k, x, 12, hd + 0.5);
		for (const x of [-22, 22]) win(k, x, 12, -hd - 0.5);
		for (const s of [-1, 1]) winX(k, s * (hw + 0.5), 0, 12, s);
		if (o.shop) {                                                                // an open shop front: counter, goods, propped shutter
			const sx = dx > 0 ? -18 : 18;
			k.C('soot', sx, 8, hd + 0.5, 30, 18, 1.5); k.C('plank', sx, 0, hd + 3, 32, 10, 6); k.C('bark', sx, 10, hd + 3, 34, 3, 8);
			k.B('stripe', sx - 17, 26, hd, 34, 3, 12, [-22.5, 0, 0], [sx, 27, hd]);
			for (const [x, m] of [[-10, 'hay'], [0, 'banner'], [9, 'burlap']]) k.C(m, sx + x, 13, hd + 3, 7, 6, 5);
		}
		if (o.sign) {                                                                // a hanging sign on a bracket by the door
			const sx = dx + (dx > 0 ? -14 : 14) * (o.shop ? -1 : 1), y = n > 1 ? 34 : 24;
			k.C('bark', sx, y + 8, hd + 6, 4, 4, 12); k.C('iron', sx, y, hd + 10, 2, 8, 2); k.C('plank', sx, y - 12, hd + 10, 14, 12, 3); k.C('banner', sx, y - 9, hd + 11, 8, 6, 2);
		}
		// the roof in steps: gable to the front (ns) or to the sides
		const R = o.rise || 40, steps = 8, h = R / steps;
		for (let i = 0; i < steps; i++) {
			const t = 1 - i / steps;
			if (o.ns !== false) { const w = Math.round((W + 8) * t); k.C(o.roof, 0, T + i * h, 0, w, h, D + 10); if (w > 8) k.C('plaster', 0, T + i * h - 0.5, 0, w - 8, h, D + 11); }
			else { const d = Math.round((D + 8) * t); k.C(o.roof, 0, T + i * h, 0, W + 10, h, d); if (d > 8) k.C('plaster', 0, T + i * h - 0.5, 0, W + 11, h, d - 8); }
		}
		if (o.ns !== false) {
			k.C('bark', 0, T + R, 0, 4, 3, D + 12);
			const z = hd + 6;
			k.C('bark', 0, T, z, 3, R - 2, 1.5); k.C('bark', 0, T, z, W - 6, 3, 1.5); k.C('bark', 0, T + 16, z, 44, 3, 1.5);
			for (const d of [-1, 1]) k.C('bark', d * 16, T + 2, z, 3, 22, 1.5, [0, 0, d * 45]);
			win(k, 0, T + 5, z - 0.5, 8, 8);
		} else {
			k.C('bark', 0, T + R, 0, W + 12, 3, 4);
			for (const s of [-1, 1]) { const x = s * (hw + 6); k.C('bark', x, T, 0, 1.5, R - 2, 3); k.C('bark', x, T, 0, 1.5, 3, D - 6); winX(k, x - s * 0.5, 0, T + 5, s, 8, 8); }
		}
		const cx = o.chim === undefined ? 22 : o.chim;
		k.B('stone', cx, T, -22, 10, R + 8, 10); k.B('soot', cx + 1, T + R + 8, -21, 8, 2, 8);
		if (o.vine) for (let i = 0; i < 18; i++) k.C('leaf', -hw + 4 + (i % 3) * 3, i * 3, hd + 1, 5 + (i % 2), 5, 3);
		if (o.smith) {                                                               // the forge under a lean-to on the east side
			const x0 = hw;
			for (const z of [-20, 16]) k.B('bark', x0 + 22, 0, z, 5, 34, 5);
			k.B('slate', x0, 34, -24, 30, 4, 46, [0, 0, -15], [x0, 36, 0]);
			k.B('stone', x0 + 2, 0, -22, 18, 20, 20); k.C('flame', x0 + 11, 20, -12, 12, 5, 12); k.C('soot', x0 + 11, 25, -12, 14, 2, 14);
			k.B('stone', x0 + 4, 20, -22, 14, 60, 10); k.B('soot', x0 + 5, 80, -21, 12, 2, 8);
			oct(k, 'bark', x0 + 12, 0, 10, 5, 8); k.C('iron', x0 + 12, 8, 10, 14, 5, 7); k.C('iron', x0 + 21, 9, 10, 5, 3, 4);
		}
	});
	P.c_gs_house_shop = gsHouse({ roof: 'roof', door: -18, shop: true, sign: true, chim: -30 });
	P.c_gs_house_low = gsHouse({ n: 1, base: 'plaster', roof: 'hay', rise: 36, ns: false, door: -8, vine: true, chim: 24 });
	P.c_gs_house_tall = gsHouse({ n: 3, D: 80, roof: 'roof', rise: 44, chim: 22 });
	P.c_gs_house_back = gsHouse({ roof: 'slate', ns: false, door: 14, chim: -30 });
	P.c_gs_house_smith = gsHouse({ roof: 'roof', door: -14, sign: true, smith: true, chim: -30 });
	// the church tower at game scale, four tiles square: buttressed corners, a round-headed door, lancets, the belfry with its
	// bell, a stepped slate spire and a cross; ivy up one side
	P.c_gs_church = piece(k => {
		const hw = 32;
		k.B('stone', -hw, -8, -hw, 64, 160, 64);
		for (const y of [40, 92, 140]) k.B('stone', -hw - 2, y, -hw - 2, 68, 5, 68);
		for (const x of [-hw - 4, hw - 6]) for (const z of [-hw - 4, hw - 6]) { k.B('stone', x, -8, z, 10, 100, 10); k.B('stone', x + 1, 92, z + 1, 8, 20, 8); }
		k.C('soot', 0, 0, hw + 0.5, 22, 36, 1.5); k.C('plank', 0, 0, hw + 0.5, 18, 32, 2); k.C('stone', 0, 36, hw + 1, 26, 5, 3); k.C('stone', 0, 41, hw + 1, 18, 4, 3);
		k.C('iron', 5, 16, hw + 2, 3, 3, 1); k.C('stone', 0, -1, hw + 2, 28, 2, 6); k.C('stone', 0, -2, hw + 6, 32, 2, 6);
		for (const s of [-1, 1]) for (const f of [0, 1]) {                         // lancets on every face
			const y = 54 + f * 46;
			k.C('soot', 0, y, s * (hw + 0.5), 8, 22, 1.5); k.C('stone', 0, y + 22, s * (hw + 1), 12, 4, 3); k.C('stone', 0, y - 3, s * (hw + 1), 12, 3, 3);
			k.C('soot', s * (hw + 0.5), y, 0, 1.5, 22, 8); k.C('stone', s * (hw + 1), y + 22, 0, 3, 4, 12); k.C('stone', s * (hw + 1), y - 3, 0, 3, 3, 12);
		}
		k.B('stone', -hw, 152, -hw, 64, 6, 64);                                     // the belfry: corner piers, openings, the bell
		for (const x of [-hw, hw - 12]) for (const z of [-hw, hw - 12]) k.B('stone', x, 158, z, 12, 34, 12);
		for (const s of [-1, 1]) { k.B('stone', -hw, 158, s > 0 ? hw - 4 : -hw, 64, 6, 4); k.B('stone', s > 0 ? hw - 4 : -hw, 158, -hw, 4, 6, 64); }
		k.B('bark', -hw + 6, 186, -3, 52, 6, 6);
		[[11, 4], [10, 5], [9, 5], [7, 5], [5, 4]].reduce((y, [r, h]) => { oct(k, 'iron', 0, y, 0, r, h); return y - h; }, 182);
		k.B('stone', -hw - 2, 192, -hw - 2, 68, 6, 68);
		for (const x of [-hw - 2, hw - 6]) for (const z of [-hw - 2, hw - 6]) k.B('stone', x, 198, z, 8, 10, 8);
		[[60, 198], [52, 208], [44, 218], [36, 228], [28, 238], [20, 248], [12, 258]].forEach(([w, y]) => k.C('slate', 0, y, 0, w, 10, w));
		k.C('iron', 0, 268, 0, 4, 16, 4); k.C('iron', 0, 276, 0, 12, 4, 4);
		for (let i = 0; i < 30; i++) k.C('leaf', hw - 14 + (i % 3) * 3, i * 3.5, hw + 1, 5 + (i % 2), 5, 3);
		for (let i = 0; i < 20; i++) k.C('leaf', hw + 1, i * 3, -10 + (i % 4) * 3, 3, 5, 5 + (i % 2));
	});
	// owner 2026-12-31, "the thinnest": no stick under 5 texels either way, no board under 3; grown about its own middle so
	// the layout and the gaps between parts stay. Water and leaf are surfaces, left alone.
	const thicken = ([m, f, t, rot, piv]) => {
		if (m === 'water' || m === 'leaf') return [m, f, t, rot, piv];
		f = [...f]; t = [...t];
		const ax = [0, 1, 2].sort((a, b) => (t[a] - f[a]) - (t[b] - f[b])), grow = (i, to) => { const d = to - (t[i] - f[i]); if (d > 0) { f[i] -= d / 2; t[i] += d / 2; } };
		if (t[ax[1]] - f[ax[1]] < 5) { grow(ax[0], 5); grow(ax[1], 5); }
		for (const i of ax) grow(i, 3);
		return [m, f, t, rot, piv];
	};
	for (const n in P) P[n] = P[n].map(thicken);
	return P;
})());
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
// ---------------------------------------------------------------- river valley landmarks (owner, 2026-12-30: bridge tower, water castle, wreck)
// a ship's planked side of 1..7 levels (zero = the foot of the face; the north face of a tile): clinker strakes in two tones, a tarred
// waterline, a heavy wale under the top; the `win` variant has a stern-gallery window with a round head and a frame
const rwHull = (n, win) => piece(k => {
	const h = n * 8;
	k.B('plank', -8, 0, -10, 16, h, 2);                                                   // flat and plain, NDS-style (owner): one wale, no strakes
	if (h >= 16) k.B('bark', -8, h - 7, -11, 16, 4, 2);
	if (win) {
		const y0 = Math.max(6, h - 30);
		k.B('soot', -4, y0, -11, 8, 14, 1); k.C('soot', 0, y0 + 14, -10.6, 6, 3, 1);
		k.B('plank', -5.5, y0 - 2, -11.6, 11, 2, 2); k.B('plank', -0.5, y0, -11.4, 1, 14, 0.8); k.B('plank', -4, y0 + 7, -11.4, 8, 1, 0.8);
		for (const x of [-6, 4.5]) k.B('bark', x, y0 - 2, -11.8, 1.5, 19, 1.5);
	}
});
for (let n = 1; n <= 7; n++) PIECES['c_rw_hull' + n] = rwHull(n, false);
for (let n = 4; n <= 7; n++) PIECES['c_rw_hullwin' + n] = rwHull(n, true);
// a flat deck board over a tile (zero = the deck): one plank tone and a single seam, NDS-style (owner)
// the wreck's deck (zero = the deck): four dark weathered boards, flat; v1 a board gone to a black hole, v2 moss creeping over it,
// v3 a board sprung and tilted up, v0 whole. Dark bark, not the pale plank: on the deck the pale wood washes out to sand (owner).
const rwDeck = v => piece(k => {
	for (let i = 0; i < 4; i++) {
		const z = -8 + i * 4;
		if (v === 1 && i === 2) { k.B('soot', -8, 0, z, 16, 0.4, 4); k.B('bark', -8, 0, z, 5, 1, 4); continue; }
		if (v === 3 && i === 1) { k.B('bark', -8, 0, z, 16, 1, 4, [0, 0, 8]); continue; }
		k.B('soot', -8, 0, z, 16, 1, 4);
		k.B('char', -8, 1, z + 3.6, 16, 0.2, 0.4);
	}
	if (v === 2) { k.B('leaf', -6, 1, -6, 7, 0.5, 6); k.B('leaf', 0, 1, 2, 5, 0.5, 4); k.B('leaf', -2, 1, -1, 3, 0.8, 3); }
});
PIECES.c_rw_deck0 = rwDeck(0); PIECES.c_rw_deck1 = rwDeck(1); PIECES.c_rw_deck2 = rwDeck(2); PIECES.c_rw_deck3 = rwDeck(3);
// weed hanging down a hull side (zero = the deck edge, on the -z face): moss and weed strands of different lengths, as the tide left them
PIECES.c_rw_weed = piece(k => {
	for (const [x, l] of [[-6, 14], [-3, 22], [0, 10], [3, 26], [6, 16]]) { k.B('leaf', x, -l, -11.4, 2, l, 1); k.B('mire', x, -l - 4, -11.4, 2, 4, 1); }
	k.B('leaf', -8, -3, -11.6, 16, 3, 1);
});
// a mast (zero = the deck it stands on): a fished spar with iron bands and rope wooldings, a yard across it, the top broken off for `broken`
const rwMast = (len, yard, broken) => piece(k => {
	k.C('bark', 0, 0, 0, 10, 4, 10); k.C('plank', 0, 0, 0, 7, len, 7);
	for (let y = 10; y < len - 6; y += 18) { k.C('iron', 0, y, 0, 8, 1.5, 8); k.C('canvas', 0, y + 4, 0, 8, 3, 8); }
	if (yard) { k.C('bark', 0, yard, 0, 4, 4, 70); for (const z of [-30, 30]) k.C('canvas', 0, yard - 3, z, 3, 3, 3); }
	if (broken) { k.C('plank', 1, len, 1, 4, 5, 4, [0, 0, 14]); k.C('plank', -2, len, -1, 3, 3, 3); }
	else { k.C('bark', 0, len, 0, 9, 3, 9); k.C('plank', 0, len + 3, 0, 4, 14, 4); }
});
PIECES.c_rw_mast10 = rwMast(64, 0, true);
PIECES.c_rw_mast20 = rwMast(100, 78, true);
PIECES.c_rw_mast26 = rwMast(112, 92, false);
// the ship's wheel on its stand (zero = the deck; the wheel faces north)
PIECES.c_rw_wheel = piece(k => {
	k.B('bark', -3, 0, -2, 6, 13, 5); k.B('plank', -4, 13, -2.5, 8, 2, 6);
	k.C('bark', 0, 17, -4, 5, 5, 2);
	for (let a = 0; a < 180; a += 22.5) k.C('plank', 0, 19.5, -4.5, 1.5, 22, 1.2, [0, 0, a]);
	for (let a = 0; a < 360; a += 30) { const r = 8.5, t = a * Math.PI / 180; k.C('bark', r * Math.cos(t), 19.5 + r * Math.sin(t) - 1, -4.5, 5, 2, 1.8, [0, 0, a + 90]); }
});
// a stern lantern on its iron bracket (zero = the top of the bulwark)
PIECES.c_rw_lantern = piece(k => {
	k.B('iron', -1, 0, -1, 2, 14, 2); k.B('iron', -1, 13, -1, 2, 2, 7);
	k.B('iron', -3, 6, 2, 6, 1.5, 6); k.B('soot', -2.5, 7.5, 2.5, 5, 6, 5); k.B('iron', -3, 13.5, 2, 6, 1.5, 6); k.C('iron', 0, 15, 5, 2, 2, 2);
});
// merlons on a wall-walk's outer edge (zero = the walk; the north edge of the tile): two merlons and an embrasure between
PIECES.c_rw_merlons = piece(k => {
	k.B('stone', -8, 0, -8, 16, 4, 4);
	for (const x of [-8, 2]) { k.B('stone', x, 4, -8, 6, 10, 4); k.B('stone', x - 0.3, 14, -8.3, 6.6, 1.5, 4.6); }
	k.B('moss', -3, 4, -7, 4, 1, 2);
});
// a conical slate roof for a round tower of radius `r` tiles (zero = the tower top at its centre): an octagonal eave, courses rising
// to a lead finial and a pennant
const rwCone = (r, tall) => piece(k => {
	const w0 = r * 32 + 8, H = tall;
	k.C('stone', 0, -2, 0, w0 - 4, 2, w0 - 4); k.C('stone', 0, -2, 0, w0 - 4, 2, w0 - 4, [0, 45, 0]);
	for (let y = 0; y < H; y += 4) {
		const w = Math.max(3, w0 * (1 - y / H));
		k.C('slate', 0, y, 0, w, 4, w); k.C('slate', 0, y, 0, w * 0.98, 4, w * 0.98, [0, 45, 0]);
	}
	k.C('iron', 0, H, 0, 2, 12, 2); k.C('banner', 0, H + 6, 5, 1, 6, 9);
});
PIECES.c_rw_cone3 = rwCone(1.6, 56);
PIECES.c_rw_cone5 = rwCone(2.1, 76);
// ---------------------------------------------------------------- deep forest landmark rooms (forest_3 The Hollow Oak, forest_4 The Outlaw Treetops)
// a giant's crown sitting on a trunk's flat top (zero = that top): boughs out from the middle, then uneven heads of leaves; `off` moves the
// middle (texels) when the trunk's centre is not the anchor tile's, `bias` leans the crown into the room, `n` heads, `r` their size
// a whole giant (zero = the ground at its foot): one bark trunk `th` texels high on flaring buttresses, ridged, a burl or two; the crown on top
const foGiant = (off, tr, th, reach, seed) => piece(k => {
	const [ox, oz] = off;
	for (let y = -8, i = 0; y < th; y += 16, i++) clump(k, 'bark', ox, y, oz, tr * (1.06 - 0.12 * y / th), 18);
	for (let i = 0; i < 9; i++) {
		const a = i / 9 * Math.PI * 2 + seed * 0.7, r = tr * (1.0 - 0.06 * (i % 3)), rot = [0, -Math.round(a * 180 / Math.PI / 22.5) * 22.5, 0];
		k.C('bark', ox + Math.cos(a) * r, -8, oz + Math.sin(a) * r, 7, th * (0.55 + (i % 4) * 0.12), 7, rot);                 // ridges
		if (i % 3 !== 1) k.C('bark', ox + Math.cos(a) * (tr + 8), -10, oz + Math.sin(a) * (tr + 8), 18, 26 - (i % 2) * 8, 12, rot);   // buttresses
	}
	for (const [f, y] of [[0.3, 0.4], [2.2, 0.62]]) clump(k, 'bark', ox + Math.cos(f) * tr, th * y, oz + Math.sin(f) * tr, 8, 12);
	for (let i = 0; i < 14; i++) { const a = i * 1.7 + seed, y = th * (0.2 + (i % 7) * 0.09); k.C('leaf', ox + Math.cos(a) * (tr + 1), y, oz + Math.sin(a) * (tr + 1), 5, 5 + (i % 3) * 3, 4, [0, -Math.round(a * 180 / Math.PI / 22.5) * 22.5, 0]); }
	const K = { C: (m, x, y, z, ...r) => k.C(m, x, y + th, z, ...r), B: (m, x, y, z, ...r) => k.B(m, x, y + th, z, ...r) };
	crownOn(K, off, tr, reach, seed);
});
const crownOn = (k, off, tr, reach, seed) => {
	const [ox, oz] = off, rnd = i => { const v = Math.sin(seed * 91.7 + i * 12.9898) * 43758.5453; return v - Math.floor(v); };
	// the bole carries on above the trunk's blocks, a little wider so it hides their top edge, and narrows to the fork
	[[1.08, -12, 20], [0.95, 6, 18], [0.78, 22, 16], [0.58, 36, 14]].forEach(([f, y, h]) => clump(k, 'bark', ox, y, oz, tr * f, h));
	for (let i = 0; i < 6; i++) { const a = i / 6 * Math.PI * 2 + seed; k.C('bark', ox + Math.cos(a) * tr * 0.98, -14, oz + Math.sin(a) * tr * 0.98, 8, 40, 8, [0, -Math.round(a * 180 / Math.PI / 22.5) * 22.5, 0]); }
	// great limbs out of the bole, thick where they leave it and thinning, out and up, each ending in its own head of leaves
	const n = 6;
	for (let i = 0; i < n; i++) {
		const a = (i + rnd(i) * 0.5) / n * Math.PI * 2, y0 = 14 + rnd(i + 10) * 22, r0 = tr * (0.5 + (y0 < 26 ? 0.25 : 0));
		const out = tr + reach * (0.55 + rnd(i + 20) * 0.4), y1 = y0 + 24 + rnd(i + 30) * 22;
		const x0 = ox + Math.cos(a) * r0, z0 = oz + Math.sin(a) * r0, x1 = ox + Math.cos(a) * out, z1 = oz + Math.sin(a) * out;
		for (let t = 0; t <= 1.001; t += 0.1) {
			const w = 26 - t * 18;
			k.C('bark', x0 + (x1 - x0) * t, y0 + (y1 - y0) * Math.sqrt(t) - w / 2, z0 + (z1 - z0) * t, w, w, w, [0, -Math.round(a * 180 / Math.PI / 22.5) * 22.5, 0]);
		}
		const xm = x0 + (x1 - x0) * 0.55, zm = z0 + (z1 - z0) * 0.55, ym = y0 + (y1 - y0) * 0.75, b = a + (i % 2 ? 0.8 : -0.8);
		for (let t = 0; t <= 1.001; t += 0.25) k.C('bark', xm + Math.cos(b) * 20 * t, ym + 10 * t - 3, zm + Math.sin(b) * 20 * t, 7, 7, 7);
		foliage(k, xm + Math.cos(b) * 22, ym + 16, zm + Math.sin(b) * 22, reach * 0.32, seed * 20 + i + 50);
		foliage(k, x1, y1 + reach * 0.24, z1, reach * (0.44 + rnd(i + 40) * 0.12), seed * 20 + i + 1);
		for (const [dx, dz, len] of [[6, 4, 16], [-7, -3, 12], [2, -8, 20]]) { k.C('leaf', x1 + dx, y1 - len + 2, z1 + dz, 3, len, 3); k.C('leaf', x1 + dx, y1 - len - 2, z1 + dz, 2, 4, 2); }
	}
	// the middle: heads over the fork
	foliage(k, ox, 72, oz, tr * 0.95, seed * 20 + 90); foliage(k, ox + tr * 0.4, 86, oz - tr * 0.3, tr * 0.6, seed * 20 + 91); foliage(k, ox - tr * 0.4, 80, oz + tr * 0.4, tr * 0.6, seed * 20 + 92);
};
PIECES.c_fo_crown_oak = foGiant([8, 8], 42, 112, 64, 1);                               // the oak: its middle on the anchor's south-east corner
PIECES.c_fo_crown_a = foGiant([0, 0], 38, 144, 50, 2);
PIECES.c_fo_crown_b = foGiant([0, 0], 38, 152, 46, 3);
PIECES.c_fo_crown_c = foGiant([0, 0], 38, 144, 54, 4);
// the oak's hollow: a dark mouth in the trunk face behind the anchor tile (zero = the shoulder it opens on), swollen bark round it,
// a lamp hung in it and a curtain of sacking half drawn
PIECES.c_fo_hollow = piece(k => {
	k.C('soot', 8, 0, -9, 22, 30, 2);
	for (const [x, y, w, h] of [[-5, 0, 6, 32], [21, 0, 6, 30], [8, 29, 26, 6], [8, 35, 16, 4]]) k.C('bark', x, y, -8, w, h, 4);
	k.B('burlap', 0, 6, -8.5, 7, 24, 1); k.B('bark', -3, 29, -8.5, 22, 2, 2);
	k.B('iron', 12, 20, -9, 3, 4, 3); k.B('flame', 12.5, 17, -8.5, 2, 3, 2);
	k.C('hay', 8, 0, -6, 14, 2, 4);
});
// an outlaw's hut on a platform, one tile (zero = the deck): plank walls against the trunk behind (+z), the door to the front (-z), a
// thatched roof; `v` changes the lean-to and what is hung on it
const foHut = v => piece(k => {
	k.B('plank', -7, 0, -5, 14, 17, 12); k.B('bark', -8, 0, -6, 2, 19, 2); k.B('bark', 6, 0, -6, 2, 19, 2);
	for (const y of [5, 11]) k.B('bark', -8, y, -6.5, 16, 1, 1);
	k.B('soot', -3, 0, -6, 6, 11, 1.5); k.B('burlap', -3, 6, -6.5, 6, 5, 1);
	for (let i = 0; i < 4; i++) k.B('hay', -9 + i * 0.3, 17 + i * 3, -8 + i * 3, 18 - i * 0.6, 3, 16 - i * 3);
	k.B('hay', -9, 16, -9, 18, 2, 5);
	if (v === 0) { k.B('canvas', 7, 4, -4, 1, 9, 6); k.B('bark', 7.5, 13, -5, 1, 1, 8); }
	if (v === 1) { for (const z of [-3, 1]) clump(k, 'plank', -10, 0, z, 2.5, 7); }
	if (v === 2) { k.B('burlap', -10, 0, -4, 4, 6, 6); k.B('bark', 8, 8, -3, 1, 10, 1); k.B('iron', 8.5, 12, -3, 1, 4, 3); }
});
PIECES.c_fo_hut0 = foHut(0); PIECES.c_fo_hut1 = foHut(1); PIECES.c_fo_hut2 = foHut(2);
// a rope rail along one edge of a platform tile (zero = the deck; the rail on the -z edge): two posts and two sagging ropes
PIECES.c_fo_rail = piece(k => {
	for (const x of [-7, 5]) k.B('bark', x, -2, -8, 2, 14, 2);
	k.B('burlap', -8, 10, -7.5, 16, 1, 1); k.B('burlap', -8, 5, -7.5, 16, 1, 1); k.B('burlap', -2, 4, -7.5, 4, 1, 1);
});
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
