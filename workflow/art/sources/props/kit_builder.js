// Builds the art migration's test kit in Blockbench, one model per Synty model it stands in for, from the measured size of
// each (specs: {ModelName: {family, min:[x,y,z], max:[x,y,z]}} in Blockbench units, 16 = 1 tile). Run through the Blockbench
// MCP's execute_script: read this file, new Function it, call build(names). Shapes are recipes per family, not copies of
// the Synty meshes; colours follow workflow/art/style_direction.md ("chosen for the watercolor pass").
// Output: art/kit/props/auto/<ModelName>.gltf and workflow/art/sources/props/auto/<ModelName>.bbmodel.
const ROOT = 'C:/Users/bersa/Downloads/tactics_rpg_main/';
const RAMP = {
	leaf: ['#808754', '#676c43', '#494d30', '#31331f'], bark: ['#977a61', '#735c49', '#504033', '#3a2e25'],
	plank: ['#b49374', '#977a61', '#735c49', '#504033'], stone: ['#918e84', '#7a786f', '#5f5d55', '#44433d'],
	roof: ['#a46a40', '#8a5936', '#6e472b', '#523520'], hay: ['#8f7a42', '#776636', '#5f522b', '#463c20'],
	canvas: ['#847d66', '#706a56', '#595445', '#423e33'], water: ['#4a94a6', '#3d7a89', '#31626e', '#264c55'],
	iron: ['#6b6960', '#55534c', '#3f3e39', '#2d2c28'], flame: ['#8c4a30', '#7d412b', '#643022', '#4a241a'],
	soot: ['#4a3e36', '#372e29', '#27211d', '#1a1614'], burlap: ['#8c7254', '#755f46', '#5d4c38', '#46392a'], petal: ['#a8965a', '#a46a40', '#a39c86', '#8a5936'],
};
const hex = h => [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16));
const hash = (a, b, c) => { let h = Math.imul((Math.floor(a) * 73856093) ^ (Math.floor(b) * 19349663) ^ (Math.floor(c) * 83492791), 2654435761) >>> 0; return (h % 1000) / 1000; };
const mod = (a, n) => ((a % n) + n) % n;
const seedOf = s => { let h = 7; for (const c of s) h = (h * 31 + c.charCodeAt(0)) % 100000; return h; };

// ---------------------------------------------------------------- shapes
function shapes(name, spec) {
	const fam = spec.family, [x0, y0, z0] = spec.min, [x1, y1, z1] = spec.max;
	const W = Math.max(1, x1 - x0), H = Math.max(1, y1), D = Math.max(1, z1 - z0);
	const cx = (x0 + x1) / 2, cz = (z0 + z1) / 2, seed = seedOf(name);
	let n = 0; const rnd = () => hash(seed, ++n, 5);
	const out = [];
	const half = v => Math.round(v * 2) / 2;
	// box from its lower corner and size; sizes snap to whole texels
	const B = (mat, x, y, z, w, h, d, rot) => {
		w = Math.max(1, Math.round(w)); h = Math.max(1, Math.round(h)); d = Math.max(1, Math.round(d));
		x = half(x); y = half(y); z = half(z);
		out.push([mat, [x, y, z], [x + w, y + h, z + d], rot]);
	};
	const C = (mat, mx, y, mz, w, h, d, rot) => B(mat, mx - Math.max(1, Math.round(w)) / 2, y, mz - Math.max(1, Math.round(d)) / 2, w, h, d, rot);
	const oct = (mat, mx, y, mz, r, h) => { C(mat, mx, y, mz, r * 2, h, r * 1.4); C(mat, mx, y - 0.5, mz, r * 1.4, h, r * 2); };
	const post = (mat, mx, mz, h, t = 2, y = 0) => C(mat, mx, y, mz, t, h, t);
	const alongZ = D >= W;                       // long axis
	const L = Math.max(W, D), S = Math.min(W, D);
	// place in a frame whose long axis is "l" and short is "s", centred on the footprint
	const LS = (mat, s, y, l, ws, h, wl, rot) => {
		if (alongZ) C(mat, cx + s, y, cz + l, ws, h, wl, rot);
		else C(mat, cx + l, y, cz + s, wl, h, ws, rot && [-rot[2], -rot[1], -rot[0]]);
	};
	const wheel = (s, l, r) => { LS('bark', s, 0, l, 2, r * 2, r * 1.4); LS('bark', s, r * 0.3, l, 2, r * 1.4, r * 2); LS('iron', s, r - 1, l, 3, 2, 2); };
	// two slabs meeting at a ridge along the long axis; returns the rise
	const gable = (mat, span, len, base, rise, thick = 2) => {
		const hs = span / 2; let ang = 22.5; if (rise >= hs * 0.7) ang = 45; if (rise >= hs * 1.7) ang = 67.5;
		const r = hs * Math.tan(ang * Math.PI / 180), slab = hs / Math.cos(ang * Math.PI / 180) + 2;
		for (const k of [1, -1]) LS(mat, k * hs / 2, base + r / 2 - thick / 2, 0, slab, thick, len, [0, 0, -k * ang]);
		LS('bark', 0, base + r - 1, 0, 2, 2, len + 2);
		return r;
	};
	const gableFill = (mat, span, len, base, r) => { for (let i = 0; i < 4; i++) for (const e of [-1, 1]) LS(mat, 0, base + i * r / 4, e * (len / 2 - 1.5), span * (1 - (i + 0.7) / 4), Math.max(1, r / 4), 2); };
	const house = (wall, roof, span, len, height) => {
		const wallH = height * 0.55;
		LS(wall, 0, 0, 0, span - 4, wallH, len - 4);
		for (const a of [-1, 1]) for (const b of [-1, 1]) LS('bark', a * (span / 2 - 2), 0, b * (len / 2 - 2), 2, wallH + 1, 2);
		LS('bark', 0, wallH - 2, 0, span - 3, 2, len - 3);
		LS('stone', 0, 0, 0, span - 3, 3, len - 3);
		LS('bark', 0, 0, len / 2 - 2, Math.min(10, span * 0.28), Math.min(18, wallH * 0.8), 1);
		for (const k of [-1, 1]) for (const t of [-0.25, 0.25]) LS('iron', k * (span / 2 - 2), wallH * 0.38, t * len, 1, Math.min(8, wallH * 0.35), Math.min(7, len * 0.14));
		const r = gable(roof, span, len, wallH, height - wallH);
		gableFill(wall, span - 4, len - 4, wallH, r);
	};
	const cone = (mat, mx, mz, base, r, h) => { const steps = Math.max(3, Math.round(h / 6)); for (let i = 0; i < steps; i++) oct(mat, mx, base + i * h / steps, mz, Math.max(1, r * (1 - i / steps)), h / steps + 1); };
	const crenels = (span, len, y, th = 5) => { for (const k of [-1, 1]) for (let l = -len / 2 + 3; l <= len / 2 - 3; l += 10) LS('stone', k * (span / 2 - 2), y, l, 4, th, 5); };
	const blob = (mat, mx, y, mz, w, h, d) => { C(mat, mx, y, mz, w, h * 0.75, d); C(mat, mx + (rnd() - 0.5) * 2, y + h * 0.7, mz + (rnd() - 0.5) * 2, w * 0.65, h * 0.3, d * 0.65); };
	const scatter = (count, f) => { for (let i = 0; i < count; i++) { const a = i * 2.4 + rnd(), r = Math.sqrt((i + 0.5) / count) * 0.5; f(cx + Math.cos(a) * r * W * 0.85, cz + Math.sin(a) * r * D * 0.85, i); } };
	const cards = (mat, mx, mz, w, h) => { for (const a of [0, 60, -60]) C(mat, mx, 0, mz, w, h * (0.8 + rnd() * 0.2), 0.0001, [0, a, 0]); };
	const barrel = (mx, y, mz, r, h) => { oct('plank', mx, y, mz, r, h); oct('iron', mx, y + h * 0.18, mz, r + 0.5, 1); oct('iron', mx, y + h * 0.74, mz, r + 0.5, 1); };
	const crate = (mx, y, mz, s) => { C('plank', mx, y, mz, s, s, s); for (const a of [-1, 1]) for (const b of [-1, 1]) C('bark', mx + a * (s / 2 - 0.5), y - 0.5, mz + b * (s / 2 - 0.5), 2, s + 1, 2); };
	const sack = (mx, y, mz, w, h) => { C('burlap', mx, y, mz, w, h * 0.75, w * 0.85); C('burlap', mx, y + h * 0.7, mz, w * 0.5, h * 0.2, w * 0.45); C('bark', mx, y + h * 0.88, mz, 2, h * 0.12, 2); };

	// pieces of castles and churches are assemblies' building blocks: by their own names
	if (fam === 'piece') {
		if (/Wall_Gate/.test(name)) { for (const k of [-1, 1]) C('stone', cx + k * W * 0.34, 0, cz, W * 0.32, H - 6, D - 2); C('stone', cx, H * 0.7, cz, W * 0.4, H * 0.3 - 6, D - 2); C('plank', cx, 0, cz, W * 0.36, H * 0.7, 3); crenels(D, W, H - 6, 6); }
		else if (/Tower_Wall_Top/.test(name)) { C('stone', cx, 0, cz, W, H * 0.5, D); for (let x = x0 + 3; x < x1 - 2; x += 10) for (const k of [-1, 1]) C('stone', x, H * 0.5, cz + k * (D / 2 - 2), 5, H * 0.5, 4); }
		else if (/Wood_Battlement/.test(name)) { C('plank', cx, H * 0.35, cz, W, 3, D); for (const a of [-1, 1]) for (const b of [-1, 0, 1]) post('bark', cx + a * (D > W ? W / 2 - 2 : 0) + b * (W / 2 - 2) * (D > W ? 0 : 1), cz + a * (D / 2 - 2), H * 0.75, 3); gable('roof', Math.min(W, D), Math.max(W, D), H * 0.7, H * 0.3); }
		else if (/Wall_01/.test(name)) { C('stone', cx, 0, cz, W, H - 7, D - 3); C('stone', cx, 0, cz, W - 1, 6, D); crenels(D - 1, W, H - 7, 7); }
		else if (/Tower_Round_Top|Tower_Top/.test(name)) { const r = Math.min(W, D) / 2; oct('bark', cx, 0, cz, r, 3); cone('roof', cx, cz, 2, r - 0.5, H - 2); }
		else if (/Roof_Spire/.test(name)) { cone('roof', cx, cz, 0, Math.min(W, D) / 2, H - 4); post('iron', cx, cz, 5, 1, H - 5); }
		else if (/Tower_Round/.test(name)) { const r = Math.min(W, D) / 2; oct('stone', cx, 0, cz, r - 1, H); oct('stone', cx, H - 3, cz, r, 2.5); C('iron', cx, H * 0.35, cz + r - 1.5, 3, 9, 1); C('iron', cx + r - 1.5, H * 0.35, cz, 1, 9, 3); }
		else if (/Castle_Tower_01/.test(name)) { C('stone', cx, 0, cz, W - 2, H, D - 2); C('stone', cx, H - 3, cz, W, 3.5, D); for (const k of [-1, 1]) { C('iron', cx, H * 0.35, cz + k * (D / 2 - 1), 3, 9, 1); C('iron', cx + k * (W / 2 - 1), H * 0.35, cz, 1, 9, 3); } }
		else if (/Church_Tower/.test(name)) { const wallH = H * 0.7; C('stone', cx, 0, cz, W - 4, wallH, D - 4); C('bark', cx, wallH - 2, cz, W - 2, 2, D - 2); C('iron', cx, wallH * 0.65, cz + D / 2 - 2, 7, 10, 1); cone('roof', cx, cz, wallH, Math.min(W, D) / 2, H - wallH); }
		else if (/Church/.test(name)) house('stone', 'roof', S, L, H);
		else if (/Door/.test(name)) { C('plank', cx, 0, cz, W - 4, H - 3, 3); for (const k of [-1, 1]) C('stone', cx + k * (W / 2 - 1.5), 0, cz, 3, H, D); C('stone', cx, H - 3, cz, W, 3, D); C('iron', cx, H * 0.3, cz + 1.5, W - 6, 2, 1); C('iron', cx, H * 0.65, cz + 1.5, W - 6, 2, 1); }
		else if (/Flagpole/.test(name)) { post('bark', cx, cz, H, 2); C('iron', cx, H - 1, cz, 3, 2, 3); }
		else if (/Flag/.test(name)) B('roof', x0, y0, cz - 0.5, W, y1 - y0, 1);
		else if (/Pillar/.test(name)) { C('stone', cx, 0, cz, W - 2, H, D - 1); C('stone', cx, 0, cz, W, 5, D); C('stone', cx, H - 4, cz, W, 4.5, D); }
		else if (/Arrow_Slit/.test(name)) { B('stone', x0, y0, 0, W, y1 - y0, 1); B('iron', cx - 0.5, y0 + 2, 0.5, 1, y1 - y0 - 4, 1); }
		else C('stone', cx, 0, cz, W, H, D);
		return out;
	}

	switch (fam) {
		// ---- trees and logs
		case 'pine': {
			post('bark', cx, cz, H * 0.3, Math.max(3, W * 0.14));
			const tiers = 4;
			for (let i = 0; i < tiers; i++) { const r = Math.max(3, (S / 2) * (1 - i / (tiers + 0.6))), y = H * 0.18 + i * H * 0.2; oct('leaf', cx, y, cz, r, H * 0.11); oct('leaf', cx, y + H * 0.11, cz, r * 0.65, H * 0.09); C('hem', cx, y - 3, cz + r * 0.7, r * 1.3, 3, 0.0001); C('hem', cx, y - 3, cz - r * 0.7, r * 1.3, 3, 0.0001); }
			cone('leaf', cx, cz, H * 0.9, 3, H * 0.1); break;
		}
		case 'tree_dead': {
			const t = Math.max(3, S * 0.5);
			post('bark', cx, cz, H * 0.85, t); post('bark', cx, cz, H * 0.15, 2, H * 0.85);
			for (let i = 0; i < 3; i++) { const k = i % 2 ? 1 : -1, y = H * (0.45 + i * 0.15), len = 7 + rnd() * 6; C('bark', cx + k * len * 0.4, y, cz + (rnd() - 0.5) * 3, len, 2, 2, [0, 0, k * 45]); }
			break;
		}
		case 'log': case 'ground_logs': {
			const count = fam === 'log' ? 1 : 3, r = Math.max(2, Math.min(H, fam === 'log' ? S : S / 6) / 2);
			for (let i = 0; i < count; i++) { const s = (i - (count - 1) / 2) * S / 3.5; LS('bark', s, 0, (rnd() - 0.5) * 4, r * 2, r * 2, L * (i ? 0.7 : 1)); LS('plank', s, 0.5, 0, r * 2 - 2, r * 2 - 1, L * (i ? 0.7 : 1) + 1); }
			break;
		}
		// ---- plants
		case 'bush': case 'bush_flower': case 'thick_bush': {
			const flower = fam === 'bush_flower';
			blob('leaf', cx, 0, cz, W * 0.7, H * (flower ? 0.7 : 1), D * 0.7);
			for (let i = 0; i < 4; i++) { const a = i * 1.6 + rnd(); blob('leaf', cx + Math.cos(a) * W * 0.28, 0, cz + Math.sin(a) * D * 0.28, W * 0.45, H * (0.45 + rnd() * 0.25), D * 0.45); }
			if (flower) scatter(5, (x, z) => C('petal', x * 0.6 + cx * 0.4, H * 0.6 + rnd() * H * 0.2, z * 0.6 + cz * 0.4, 2, 2, 2));
			break;
		}
		case 'grass_med': case 'grass_short': case 'grass_tall': scatter(fam === 'grass_tall' ? 3 : 6, (x, z) => cards('blade', x, z, Math.max(6, Math.min(10, S * 0.45)), H)); break;
		case 'reeds': scatter(3, (x, z) => { cards('blade', x, z, Math.max(5, W), H * 0.8); post('hay', x, z, H, 1); C('bark', x, H - 4, z, 2, 3, 2); }); break;
		case 'flowers': scatter(7, (x, z) => { const h = H * (0.45 + rnd() * 0.5); post('leaf', x, z, h, 1); C('petal', x, h, z, 3, 2, 3); cards('blade', x, z, 6, H * 0.35); }); break;
		case 'wildflowers': scatter(9, (x, z) => { C('leaf', x, 0, z, 3, 1, 3); C('petal', x, 1, z, 2, 1, 2); }); break;
		case 'crop_field': for (let l = -L / 2 + 3; l <= L / 2 - 3; l += 6) { LS('bark', 0, 0, l, S, 1, 4); for (let s = -S / 2 + 3; s <= S / 2 - 3; s += 6) { if (alongZ) cards('crop', cx + s, cz + l, 5, H); else cards('crop', cx + l, cz + s, 5, H); } } break;
		case 'mushroom_group': scatter(4, (x, z) => { const h = H * (0.35 + rnd() * 0.45), r = 2 + rnd() * 1.5; post('canvas', x, z, h, 1); C('burlap', x, h, z, r * 1.5, 1, r * 1.5); C('burlap', x, h + 1, z, r * 0.8, 1, r * 0.8); }); break;
		// ---- rocks
		case 'rock': case 'rubble': {
			blob('rock', cx, -2, cz, W * 0.75, H + 2, D * 0.75);
			for (let i = 0; i < 3; i++) { const a = i * 2.2 + rnd(); C('rock', cx + Math.cos(a) * W * 0.3, -1, cz + Math.sin(a) * D * 0.3, W * 0.35, H * (0.35 + rnd() * 0.3), D * 0.35, [0, i % 2 ? 22.5 : -22.5, 0]); }
			break;
		}
		case 'rock_cliff': case 'cliff_face': case 'cliff_dirt': {
			const mat = fam === 'cliff_dirt' ? 'earth' : 'rock';
			C(mat, cx, 0, cz, W * 0.8, H * 0.55, D * 0.8);
			C(mat, cx - W * 0.08, H * 0.5, cz + D * 0.05, W * 0.62, H * 0.3, D * 0.62);
			C(mat, cx + W * 0.05, H * 0.76, cz - D * 0.06, W * 0.45, H * 0.24, D * 0.45);
			for (let i = 0; i < 4; i++) { const a = i * 1.57 + rnd(); C(mat, cx + Math.cos(a) * W * 0.36, 0, cz + Math.sin(a) * D * 0.36, W * 0.3, H * (0.25 + rnd() * 0.4), D * 0.3, [0, i % 2 ? 22.5 : -22.5, 0]); }
			if (fam === 'cliff_dirt') C('grasscap', cx + W * 0.05, H, cz - D * 0.06, W * 0.46, 2, D * 0.46);
			break;
		}
		case 'pebbles': scatter(7, (x, z) => C('rock', x, 0, z, 2 + rnd() * 3, 1 + rnd() * Math.max(1, H - 1), 2 + rnd() * 3)); break;
		case 'rock_pile': scatter(8, (x, z, i) => C('rock', x, i < 3 ? Math.min(H * 0.4, 3) : 0, z, 4 + rnd() * 5, Math.max(2, H * (0.4 + rnd() * 0.5)), 4 + rnd() * 5, [0, i % 2 ? 22.5 : 0, 0])); break;
		case 'stone_stack': { let y = 0; for (let i = 0; i < 4; i++) { const h = H / 4; C('rock', cx + (rnd() - 0.5) * 3, y, cz + (rnd() - 0.5) * 3, W * (0.9 - i * 0.17), h, D * (0.9 - i * 0.17), [0, i % 2 ? 22.5 : -22.5, 0]); y += h; } break; }
		// ---- buildings
		case 'house': case 'house_a': case 'hut': case 'outhouse': case 'stables': case 'tavern': case 'blacksmith': case 'ruined_chapel': {
			const wall = fam === 'blacksmith' ? 'stone' : fam === 'outhouse' || fam === 'stables' ? 'plank' : 'plaster';
			house(wall, fam === 'hut' ? 'hay' : 'roof', S, L, H);
			if (fam === 'tavern' || fam === 'house_a' || fam === 'blacksmith') { LS('stone', S * 0.22, 0, -L * 0.25, 7, H, 7); LS('iron', S * 0.22, H, -L * 0.25, 5, 1, 5); }
			break;
		}
		case 'church': { house('stone', 'roof', S, L * 0.72, H * 0.7); const tz = -L * 0.34; LS('stone', 0, 0, tz, S * 0.55, H * 0.72, S * 0.55); if (alongZ) cone('roof', cx, cz + tz, H * 0.72, S * 0.34, H * 0.28); else cone('roof', cx + tz, cz, H * 0.72, S * 0.34, H * 0.28); break; }
		case 'shelter': { for (const a of [-1, 1]) for (const b of [-1, 1]) LS('bark', a * (S / 2 - 3), 0, b * (L / 2 - 3), 3, H * 0.65, 3); LS('plank', 0, 0, 0, S - 4, 2, L - 4); gable('hay', S, L, H * 0.62, H * 0.38); break; }
		case 'well': { const r = Math.min(W, D) / 2; oct('stone', cx, 0, cz, r, H * 0.35); oct('water', cx, H * 0.35, cz, r - 3, 1); for (const k of [-1, 1]) post('bark', cx + k * (r - 1), cz, H * 0.75, 2); C('bark', cx, H * 0.55, cz, W - 2, 2, 2); gable('roof', D, W, H * 0.72, H * 0.28); break; }
		case 'windmill': { const r = S * 0.34; oct('stone', cx, 0, cz, r, H * 0.3); oct('plaster', cx, H * 0.3, cz, r * 0.8, H * 0.38); cone('roof', cx, cz, H * 0.68, r, H * 0.2); const hub = H * 0.62, front = cz + r + 2; C('bark', cx, hub - 2, front - 1, 4, 4, 4); for (const a of [45, -45]) { C('bark', cx, hub - 1, front, W * 0.95, 2, 2, [0, 0, a]); } for (const k of [-1, 1]) for (const j of [-1, 1]) C('canvas', cx + k * W * 0.22, hub + j * W * 0.22 - 3, front + 0.5, W * 0.3, 6, 1, [0, 0, k * j * 45]); break; }
		case 'waterwheel': { const r = Math.min(H, L) / 2, y = H / 2; for (const a of [0, 45, -45]) { LS('bark', 0, y - 1.5, 0, 4, 3, L * 0.95, alongZ ? [a, 0, 0] : [0, 0, -a]); LS('bark', 0, y - r + 2, 0, 3, r * 2 - 4, 3, alongZ ? [a, 0, 0] : [0, 0, -a]); } for (const k of [-1, 1]) { LS('plank', 0, y + k * (r - 2) - 2, 0, S * 0.8, 4, r * 0.8); LS('plank', 0, y - r * 0.4, k * (r - 2), S * 0.8, r * 0.8, 4); } LS('iron', 0, y - 3, 0, S, 6, 6); break; }
		// ---- debris and ruins
		case 'burnt_piece': for (let i = 0; i < 4; i++) { const h = H * (0.35 + rnd() * 0.6); if (i < 2) post('soot', cx + (i ? 1 : -1) * W * 0.35, cz + (rnd() - 0.5) * D * 0.5, h, 3); else C('soot', cx, H * (0.1 + rnd() * 0.4), cz + (rnd() - 0.5) * D * 0.5, W * 0.85, 3, 3, [0, rnd() < 0.5 ? 22.5 : -22.5, 22.5]); } break;
		case 'house_debris': scatter(7, (x, z, i) => i % 2 ? C('stone', x, 0, z, 5 + rnd() * 4, 3 + rnd() * (H - 3), 5 + rnd() * 3, [0, 22.5, 0]) : C('plank', x, rnd() * H * 0.4, z, W * 0.55, 2, 3, [0, i * 30 % 90 - 45, rnd() < 0.5 ? 22.5 : 0])); break;
		case 'ruined_house': { for (const k of [-1, 1]) { for (let l = -L / 2 + 5, i = 0; l < L / 2 - 3; l += 10, i++) LS('stone', k * (S / 2 - 3), 0, l, 4, H * (0.25 + hash(seed, i, k + 3) * 0.75), 10); for (let s = -S / 2 + 10, i = 0; s < S / 2 - 8; s += 10, i++) LS('stone', s, 0, k * (L / 2 - 3), 10, H * (0.2 + hash(seed, i, k + 9) * 0.6), 4); } scatter(6, (x, z) => C('soot', x * 0.6 + cx * 0.4, 0, z * 0.6 + cz * 0.4, 12, 2, 3, [0, rnd() * 90 - 45 > 0 ? 45 : -22.5, 0])); break; }
		case 'cart_broken': { LS('plank', 0, H * 0.3, 0, S * 0.7, 3, L * 0.8, [0, 0, 22.5]); wheel(-S * 0.42, -L * 0.2, H * 0.42); LS('bark', S * 0.35, 0, L * 0.2, S * 0.5, 2, S * 0.5); LS('bark', 0, 1, L * 0.45, 2, 2, L * 0.35); break; }
		case 'siege_fallen': { for (const k of [-1, 1]) LS('bark', k * S * 0.3, 0, 0, 4, 4, L * 0.9); LS('bark', 0, 3, 0, S * 0.8, 3, 4); LS('plank', 0, H * 0.35, 0, 4, 4, L * 0.8, alongZ ? [22.5, 0, 0] : [0, 0, -22.5]); wheel(-S * 0.45, -L * 0.3, H * 0.3); LS('soot', S * 0.2, 0, L * 0.3, S * 0.5, H * 0.2, 6, [0, 22.5, 0]); break; }
		case 'tent_burnt': { for (const k of [-1, 1]) LS('soot', 0, 0, k * (L / 2 - 3), 2, H * 0.9, 2); LS('soot', 0, H * 0.8, 0, 2, 2, L * 0.85); LS('soot', -S * 0.2, H * 0.3, -L * 0.15, S * 0.5, 2, L * 0.5, [0, 0, 45]); scatter(6, (x, z) => C('soot', x, 0, z, 6, 2 + rnd() * 4, 5, [0, 22.5, 0])); break; }
		// ---- walls and gates
		case 'fence': case 'meadow_fence': case 'bar_gate': {
			if (fam === 'bar_gate') { for (const k of [-1, 1]) LS('bark', 0, 0, k * (L / 2 - 2), 4, Math.max(H, 6), 4); for (let l = -L / 2 + 8; l < L / 2 - 5; l += 8) LS('iron', 0, 0, l, 2, Math.max(H, 6), 2); LS('plank', 0, Math.max(H, 6) * 0.6, 0, 3, 3, L); }
			else { for (const k of [-1, 0, 1]) LS('bark', 0, 0, k * (L / 2 - 1.5), 3, H, 3); for (const t of [0.35, 0.72]) LS('plank', 0, H * t, 0, Math.max(1, S), 3, L - 1); }
			break;
		}
		case 'iron_gate': { const span = L, h = H; for (let l = -span / 2 + 1; l <= span / 2 - 1; l += 4) LS('iron', 0, 0, l, 1, h * 0.92, 1); for (const t of [0.15, 0.75]) LS('iron', 0, h * t, 0, 2, 2, span); for (const k of [-1, 1]) LS('iron', 0, 0, k * (span / 2 - 1), 3, h, 3); break; }
		case 'spike_wall': case 'spike_fort': { const n2 = Math.max(2, Math.floor(L / 6)); for (let i = 0; i < n2; i++) { const l = -L / 2 + (i + 0.5) * L / n2, h = H * (0.82 + rnd() * 0.18), s = fam === 'spike_fort' ? (rnd() - 0.5) * S * 0.6 : 0; LS('bark', s, 0, l, 4, h - 4, 4); LS('plank', s, h - 4, l, 3, 2.5, 3); LS('plank', s, h - 2, l, 1, 2, 1); } LS('bark', 0, H * 0.3, 0, Math.min(S, 6), 2, L); break; }
		case 'stone_arch': case 'castle_arch': { for (const k of [-1, 1]) LS('stone', 0, 0, k * (L / 2 - L * 0.1), S - 2, H * 0.72, L * 0.2); LS('stone', 0, H * 0.72, 0, S - 1, H * 0.28, L); for (const k of [-1, 1]) LS('stone', 0, H * 0.58, k * (L / 2 - L * 0.24), S - 3, H * 0.14, L * 0.1); break; }
		case 'wall_long': case 'wall_small': { LS('stone', 0, 0, 0, S - 2, H - 3, L); LS('stone', 0, H - 3, 0, S, 3, L + 1); break; }
		case 'wall_pillar': { C('stone', cx, 0, cz, W - 3, H - 4, D - 3); C('stone', cx, 0, cz, W, 3, D); C('stone', cx, H - 4, cz, W, 4, D); break; }
		case 'tower_watch': { const w = Math.min(W, D); for (const a of [-1, 1]) for (const b of [-1, 1]) post('bark', cx + a * w * 0.32, cz + b * w * 0.32, H * 0.65, 4); for (const t of [0.22, 0.44]) { for (const k of [-1, 1]) { C('plank', cx, H * t, cz + k * w * 0.32, w * 0.7, 2, 2); C('plank', cx + k * w * 0.32, H * t, cz, 2, 2, w * 0.7); } } C('plank', cx, H * 0.62, cz, w * 0.95, 3, w * 0.95); for (const a of [-1, 1]) { C('plank', cx, H * 0.65, cz + a * w * 0.45, w * 0.95, 8, 2); C('plank', cx + a * w * 0.45, H * 0.65, cz, 2, 8, w * 0.9); } for (const a of [-1, 1]) for (const b of [-1, 1]) post('bark', cx + a * w * 0.4, cz + b * w * 0.4, H * 0.18, 2, H * 0.65); cone('roof', cx, cz, H * 0.82, w * 0.5, H * 0.18); break; }
		// ---- camp and war
		case 'tent': case 'tent_small': case 'tent_square': case 'tent_open': {
			const open = fam === 'tent_open';
			if (fam === 'tent_square' || open) {
				for (const a of [-1, 1]) for (const b of [-1, 1]) LS('bark', a * (S / 2 - 2), 0, b * (L / 2 - 2), 2, H * 0.6, 2);
				if (!open) { for (const k of [-1, 1]) LS('canvas', k * (S / 2 - 3), 0, 0, 2, H * 0.55, L - 6); LS('canvas', 0, 0, -(L / 2 - 3), S - 6, H * 0.55, 2); }
				const r = gable('stripe', S, L, H * 0.57, H * 0.43); gableFill('canvas', S - 6, L - 4, H * 0.57, r);
			} else { const r = gable('canvas', S, L, 0, H, 2); gableFill('canvas', S * 0.8, L * 0.92, 0, r * 0.8); for (const k of [-1, 1]) LS('bark', 0, 0, k * (L / 2 - 1), 2, r + 3, 2); }
			break;
		}
		case 'banner': case 'battle_banner': case 'recruiter': {
			const wide = Math.max(W, D), flat = W >= D;
			post('bark', cx, cz, H, 2); C('iron', cx, H, cz, 3, 2, 3);
			C('bark', cx, H - 3, cz, flat ? wide * 0.9 : 2, 2, flat ? 2 : wide * 0.9);
			C('roof', cx, H - 3 - H * 0.45, cz + (flat ? 1.5 : 0), flat ? Math.min(wide * 0.75, 20) : 1, H * 0.45, flat ? 1 : Math.min(wide * 0.75, 20));
			break;
		}
		case 'battle_cross': case 'grave_cross': { post('bark', cx, cz, H, 2); LS('plank', 0, H * 0.62, 0, 2, 3, Math.max(4, L)); break; }
		case 'cage': { C('plank', cx, 0, cz, W, 1, D); C('plank', cx, H - 1, cz, W, 1.5, D); for (let i = -1; i <= 1; i++) { for (const k of [-1, 1]) { post('iron', cx + i * (W / 2 - 0.5), cz + k * (D / 2 - 0.5), H - 1, 1); post('iron', cx + k * (W / 2 - 0.5), cz + i * (D / 2 - 0.5), H - 1, 1); } } break; }
		case 'camp_fire': case 'firepit': case 'brazier': case 'traveller': {
			const r = Math.max(3, Math.min(W, D) / 2);
			if (fam === 'brazier') { post('iron', cx, cz, H * 0.6, 2); C('iron', cx, H * 0.55, cz, W, 2, D); }
			else for (let i = 0; i < 7; i++) { const a = i / 7 * 6.283; C('rock', cx + Math.cos(a) * r * 0.75, 0, cz + Math.sin(a) * r * 0.75, 3, 2, 3); }
			const base = fam === 'brazier' ? H * 0.6 : 1;
			for (const a of [45, -45]) C('bark', cx, base, cz, r * 1.3, 2, 2, [0, a, 0]);
			C('flame', cx, base + 1, cz, r * 0.7, Math.max(2, H - base - 2), r * 0.7, [0, 45, 0]); C('flame', cx, base + 2, cz, r * 0.35, Math.max(2, H - base - 1), r * 0.35);
			break;
		}
		case 'target': { for (const k of [-1, 1]) LS('bark', k * S * 0.2, 0, 0, 2, H * 0.7, 2); const r = Math.min(H * 0.38, L / 2); LS('hay', 0, H - r * 2, 0, 3, r * 2, r * 1.4); LS('hay', 0, H - r * 1.7, 0, 4, r * 1.4, r * 2); LS('roof', 0, H - r * 1.4, 0, 5, r * 0.8, r * 0.8); LS('canvas', 0, H - r * 1.15, 0, 6, r * 0.3, r * 0.3); break; }
		case 'weapon_rack': { for (const k of [-1, 1]) LS('bark', 0, 0, k * (L / 2 - 1), 3, H * 0.75, 3); for (const t of [0.25, 0.68]) LS('plank', 0, H * t, 0, 2, 2, L); for (let l = -L / 2 + 6, i = 0; l < L / 2 - 4; l += 6, i++) { LS('bark', 1.5, 0, l, 1, H - 3, 1); LS('iron', 1.5, H - 4, l, 1, 4, i % 2 ? 4 : 2); } break; }
		case 'ballista': case 'catapult': case 'trebuchet': {
			for (const k of [-1, 1]) { LS('bark', k * S * 0.3, 3, 0, 3, 3, L * 0.85); for (const e of [-1, 1]) wheel(k * S * 0.43, e * L * 0.3, Math.max(4, Math.min(H * 0.2, L * 0.12))); }
			LS('plank', 0, 5, 0, S * 0.7, 2, 6); LS('plank', 0, 5, L * 0.28, S * 0.7, 2, 4);
			if (fam === 'ballista') { LS('plank', 0, H * 0.6, 0, 4, 3, L * 0.85); LS('bark', 0, 6, 0, 4, H * 0.55, 4); LS('iron', 0, H * 0.62, L * 0.3, S * 0.95, 2, 2); }
			else { for (const k of [-1, 1]) LS('bark', k * S * 0.28, 5, 0, 3, H * 0.62, 3); LS('iron', 0, H * 0.62, 0, S * 0.7, 3, 3); LS('plank', 0, H * 0.62, 0, 3, 3, L * 0.9, alongZ ? [45 - 22.5, 0, 0] : [0, 0, -22.5]); LS('stone', 0, H * 0.62 + L * 0.1, -L * 0.3, 8, 8, 8); LS('canvas', 0, H * 0.45 - L * 0.1, L * 0.4, 7, 4, 7); }
			break;
		}
		case 'pouch': sack(cx, 0, cz, Math.max(5, S * 0.8), Math.max(5, H)); break;
		case 'camp_crate': case 'crate': case 'cache': crate(cx, 0, cz, Math.min(W, H, D)); if (L > S * 1.3) LS('plank', 0, 0, L * 0.3, S * 0.7, H * 0.7, L * 0.35); break;
		// ---- village
		case 'anvil': C('bark', cx, 0, cz, W + 2, H * 0.45, S + 2); LS('iron', 0, H * 0.45, 0, S * 0.7, H * 0.2, L * 0.4); LS('iron', 0, H * 0.65, 0, S, H * 0.35, L * 0.9); break;
		case 'barrel': barrel(cx, 0, cz, Math.min(W, D) / 2, H); break;
		case 'barrel_stack': { const r = Math.max(3, S / 2); if (L > S * 2) { for (const k of [-1, 0, 1]) { if (alongZ) barrel(cx, 0, cz + k * (L / 2 - r), r, H * 0.6); else barrel(cx + k * (L / 2 - r), 0, cz, r, H * 0.6); } barrel(cx, H * 0.6, cz, r * 0.9, H * 0.4); } else { barrel(cx, 0, cz, r, H * 0.6); barrel(cx, H * 0.6, cz, r * 0.8, H * 0.4); } break; }
		case 'crate_stack': { const s = Math.min(H * 0.62, S); const n3 = Math.max(1, Math.floor(L / s)); for (let i = 0; i < n3; i++) { const l = -L / 2 + (i + 0.5) * L / n3; if (alongZ) crate(cx, 0, cz + l, s - 1); else crate(cx + l, 0, cz, s - 1); } crate(cx, s - 1, cz, H - s + 1); break; }
		case 'boat': LS('plank', 0, 0, 0, S * 0.6, 2, L * 0.7); for (const k of [-1, 1]) { LS('plank', k * (S / 2 - 1.5), 1, 0, 2, H - 1, L * 0.72); LS('plank', 0, 1, k * L * 0.4, S * 0.7, H - 1, 2); LS('bark', 0, 2, k * L * 0.46, S * 0.3, H - 2, L * 0.1); } LS('bark', 0, H * 0.6, 0, S - 2, 1, 3); break;
		case 'bridge_wood': { const deck = 0; LS('plank', 0, deck - 1, 0, S, 2, L); for (const k of [-1, 1]) { for (let l = -L / 2 + 2; l <= L / 2 - 1; l += (L - 4) / 4) LS('bark', k * (S / 2 - 1), 0, l, 2, H, 2); LS('plank', k * (S / 2 - 1), H - 3, 0, 1, 2, L); for (const e of [-0.3, 0.3]) LS('bark', k * (S / 2 - 3), y0, e * L, 3, -y0, 3); } break; }
		case 'cart': case 'hand_cart': case 'hay_cart': case 'trader': {
			const r = Math.max(3, H * 0.32);
			LS('plank', 0, r, -L * 0.08, S * 0.7, 2, L * 0.62); for (const k of [-1, 1]) { LS('plank', k * S * 0.34, r + 2, -L * 0.08, 2, H * 0.28, L * 0.62); wheel(k * S * 0.45, -L * 0.08, r); LS('bark', k * S * 0.25, r, L * 0.34, 2, 2, L * 0.34); }
			LS('plank', 0, r + 2, -L * 0.38, S * 0.7, H * 0.28, 2);
			if (fam === 'hay_cart') { LS('hay', 0, r + 2, -L * 0.08, S * 0.62, H - r - 5, L * 0.58); LS('hay', 0, H - 4, -L * 0.08, S * 0.45, 4, L * 0.4); }
			if (fam === 'trader') { if (alongZ) { sack(cx - 2, r + 2, cz - L * 0.2, 7, 8); crate(cx + 2, r + 2, cz, 6); } else { sack(cx - L * 0.2, r + 2, cz - 2, 7, 8); crate(cx, r + 2, cz + 2, 6); } }
			break;
		}
		case 'chest': { C('plank', cx, 0, cz, W, H * 0.65, D); C('plank', cx, H * 0.65, cz, W - 1, H * 0.35, D - 2); for (const t of [-0.32, 0.32]) C('iron', cx + t * W, 0, cz, 2, H + 0.5, D + 0.5); C('hay', cx, H * 0.45, cz + D / 2, 2, 3, 1); break; }
		case 'door_boarding': case 'sealed_door': { LS('plank', 0, 0, 0, Math.max(2, S - 1), H, L - 2); for (const t of [0.25, 0.7]) LS('bark', 0.5, H * t, 0, Math.max(2, S) + 1, 3, L, alongZ ? [t < 0.5 ? 22.5 : -22.5, 0, 0] : [0, 0, t < 0.5 ? 22.5 : -22.5]); break; }
		case 'gravestone': case 'shrine': { C('stone', cx, 0, cz, W, 2, D + 2); LS('stone', 0, 2, 0, Math.max(2, S - 1), H * 0.7, L * 0.85); LS('stone', 0, H * 0.7 + 2, 0, Math.max(2, S - 1), Math.max(1, H * 0.3 - 2), L * 0.5); break; }
		case 'hay_bale': { C('hay', cx, 0, cz, W, H * 0.8, D); C('hay', cx, H * 0.8, cz, W * 0.7, H * 0.2, D * 0.7); C('bark', cx - W * 0.25, 0, cz, 1, H * 0.8 + 0.5, D + 0.5); C('bark', cx + W * 0.25, 0, cz, 1, H * 0.8 + 0.5, D + 0.5); break; }
		case 'hay_pile': { oct('hay', cx, 0, cz, Math.min(W, D) / 2, H * 0.4); oct('hay', cx, H * 0.4, cz, Math.min(W, D) * 0.32, H * 0.35); C('hay', cx, H * 0.75, cz, W * 0.3, H * 0.25, D * 0.3); break; }
		case 'ladder': case 'lift': { for (const k of [-1, 1]) LS('bark', 0, 0, k * (L / 2 - 0.5), Math.max(1, S - 1), H, 1); for (let y = 4; y < H - 2; y += 6) LS('plank', 0, y, 0, 1, 1, L - 1); break; }
		case 'market_stall': {
			for (const a of [-1, 1]) for (const b of [-1, 1]) LS('bark', a * (S / 2 - 2), 0, b * (L / 2 - 3), 2, H * 0.78, 2);
			LS('plank', S * 0.22, 0, 0, S * 0.4, H * 0.36, L * 0.85); LS('bark', S * 0.22, H * 0.36, 0, S * 0.48, 2, L * 0.9);
			gable('stripe', S, L, H * 0.76, H * 0.24);
			for (let l = -L * 0.3, i = 0; l <= L * 0.3; l += L * 0.2, i++) LS(['roof', 'hay', 'leaf', 'canvas'][(i + seed) % 4], S * 0.22, H * 0.36 + 2, l, 5, 3 + (i % 2), 5);
			break;
		}
		case 'quest_board': case 'quest_giver': { for (const k of [-1, 1]) LS('bark', 0, 0, k * (L / 2 - 2), 3, H * 0.9, 3); LS('plank', 0, H * 0.35, 0, 2, H * 0.48, L - 5); for (let l = -L * 0.28, i = 0; l <= L * 0.28; l += L * 0.19, i++) LS('canvas', 1.5, H * (0.45 + (i % 2) * 0.1), l, 1, H * 0.22, L * 0.12); LS('roof', 0, H * 0.88, 0, S * 0.8 + 3, 3, L); break; }
		case 'sack': scatter(2, (x, z) => sack(x * 0.7 + cx * 0.3, 0, z * 0.7 + cz * 0.3, Math.max(5, S * 0.8), Math.max(5, H))); break;
		case 'sack_stack': { const s = Math.max(5, S * 0.55); sack(cx - s * 0.45, 0, cz, s, H * 0.6); sack(cx + s * 0.45, 0, cz, s, H * 0.6); sack(cx, H * 0.45, cz, s, H * 0.55); break; }
		case 'stool': { C('plank', cx, H - 2, cz, W, 2, D); for (const a of [-1, 1]) for (const b of [-1, 1]) post('bark', cx + a * (W / 2 - 1), cz + b * (D / 2 - 1), H - 2, 1); break; }
		case 'table': case 'workbench': { LS('plank', 0, H - 2, 0, S, 2, L); for (const a of [-1, 1]) for (const b of [-1, 1]) LS('bark', a * (S / 2 - 1.5), 0, b * (L / 2 - 1.5), 2, H - 2, 2); LS('bark', 0, H * 0.3, 0, 2, 2, L - 3); if (fam === 'workbench') { LS('iron', 0, H, -L * 0.2, 3, 2, 5); LS('plank', 0, H, L * 0.2, 4, 1, 3); } break; }
		case 'wood_pile': { const r = Math.max(2, H / 5), rows = 3; for (let row = 0; row < rows; row++) { const count = Math.max(1, Math.floor(L / (r * 2)) - row); for (let i = 0; i < count; i++) { const l = -count * r + r + i * r * 2; LS('bark', 0, row * r * 1.8, l, S, r * 2, r * 2); LS('plank', 0, row * r * 1.8 + 0.5, l, S + 1, r * 2 - 1, r * 2 - 1); } } break; }
		case 'plate': case 'ledge': C('stone', cx, 0, cz, W, Math.min(H, 3), D); break;
		default: crate(cx, 0, cz, Math.min(W, H, D));
	}
	return out;
}

// ---------------------------------------------------------------- paint: one texel of material `mat` at world point p
function texel(mat, face, p, top, i, j, w, h) {
	const side = face !== 'up' && face !== 'down';
	const a = Math.floor(side ? ((face === 'north' || face === 'south') ? p[0] : p[2]) : p[0]);
	const b = Math.floor(side ? p[1] : p[2]);
	const y = Math.floor(p[1]);
	const R = RAMP;
	const lit = (ramp, s) => ramp[Math.max(0, Math.min(3, s))];
	switch (mat) {
		case 'leaf': case 'grasscap': {
			if (face === 'down') return R.leaf[3];
			const row = Math.floor(b / 6), ax = a + mod(row, 2) * 4 + Math.floor(hash(row, 5, 2) * 3), x = mod(ax, 8) - 3.5, hh = mod(b, 6), drop = Math.abs(x) > 2.5 ? 2 : Math.abs(x) > 1.5 ? 1 : 0;
			const s = hh < 1 + drop ? 2 : (hh >= 4 && Math.abs(x) < 2.5) ? 0 : 1;
			const base = (face === 'up' || y > top * 0.5) ? 1 : 2, up = face === 'up' || y > top * 0.6;
			return lit(R.leaf, s === 0 ? (up ? base - 1 : base) : s === 2 ? base + 1 : base);
		}
		case 'bark': case 'soot': { const r = R[mat]; if (face === 'up') return r[0]; if (face === 'down') return r[3]; return r[mod(a, 3) === 0 || mod(y + Math.floor(hash(Math.floor(a / 3), 3, 1) * 6), 8) === 0 ? 2 : 1]; }
		case 'plank': {
			if (face === 'down') return R.plank[3];
			const t = side ? y : Math.floor(p[0] + p[2] * 0);
			let s = face === 'up' ? 1 : 2; if (mod(t, 4) === 0) s = 3; else if (mod(t, 4) === 3 && face === 'up') s = 0;
			return lit(R.plank, s);
		}
		case 'stone': {
			if (face === 'down') return R.stone[3];
			if (face === 'up') return R.stone[(mod(Math.floor(p[0]), 8) === 0 || mod(Math.floor(p[2]), 8) === 0) ? 2 : 0];
			const row = Math.floor(b / 6), ax = a + mod(row, 2) * 5, mortar = mod(b, 6) === 0 || mod(ax, 10) === 0;
			let s = mortar ? 3 : 1; if (!mortar && hash(Math.floor(ax / 10), row, 4) < 0.35) s = 2; if (!mortar && mod(b, 6) === 5) s -= 1;
			return lit(R.stone, s);
		}
		case 'rock': { if (face === 'down') return R.stone[3]; const blot = hash(Math.floor((p[0] + p[1]) / 6), Math.floor((p[2] - p[1]) / 6), 9); if (face === 'up') return R.stone[blot < 0.3 ? 1 : 0]; let s = y > top * 0.55 ? 1 : 2; if (blot < 0.25) s++; if (j === 0) s--; return lit(R.stone, s); }
		case 'earth': { if (face === 'up') return R.bark[0]; if (face === 'down') return R.bark[3]; const band = mod(y + Math.floor(hash(Math.floor(a / 7), 2, 3) * 3), 7) === 0; return R.bark[band ? 2 : (y > top * 0.55 ? 0 : 1)]; }
		case 'roof': {
			if (face === 'down') return R.roof[3];
			const v = side ? y : Math.floor(Math.abs(p[1]) + p[0]), row = Math.floor(v / 4), u = Math.floor(side ? a : p[2]) + mod(row, 2) * 3;
			let s = face === 'up' ? 1 : 2; if (mod(v, 4) === 0) s += 1; else if (mod(v, 4) === 3) s -= 1; if (mod(u, 6) === 0) s += 1;
			return lit(R.roof, s);
		}
		case 'plaster': { if (face === 'down') return R.canvas[3]; if (face === 'up') return R.canvas[0]; let s = 1; if (hash(Math.floor(a / 5), Math.floor(b / 4), 6) < 0.18) s = 2; if (j === 0 || mod(a, 16) === 0) s = 3; return mod(a, 16) === 0 || j === 0 ? R.bark[2] : R.canvas[s - 1 + 0]; }
		case 'burlap': { if (face === 'down') return R.burlap[3]; let s = face === 'up' ? 0 : 1; if (mod(a + b * 2, 5) === 0) s += 1; if (side && j === h - 1) s += 1; return lit(R.burlap, s); }
		case 'canvas': { if (face === 'down') return R.canvas[3]; let s = face === 'up' ? 0 : 1; if (mod(Math.floor(side ? a : p[2]), 7) === 0) s += 1; if (side && j === h - 1) s += 1; return lit(R.canvas, s); }
		case 'stripe': { if (face === 'down') return R.canvas[3]; const band = mod(Math.floor((face === 'north' || face === 'south') ? p[0] : p[2]), 12) < 6; const r = band ? R.roof : R.canvas; return r[face === 'up' ? 0 : 1]; }
		case 'hay': { if (face === 'down') return R.hay[3]; let s = face === 'up' ? 0 : 1; if (mod(a * 3 + b, 7) === 0 || mod(b, 5) === 0) s += 1; return lit(R.hay, s); }
		case 'iron': return face === 'up' || j === 0 ? R.iron[0] : face === 'down' ? R.iron[3] : R.iron[(i === 0) ? 2 : 1];
		case 'water': return R.water[mod(a + b, 5) === 0 ? 0 : 1];
		case 'moss': {   // thick moss in clumps; kept dark, since bright tops wash out to paper in the light
			const t = hash(Math.floor((p[0] + 64) / 2), Math.floor((p[2] + 64) / 2) + Math.floor(p[1] / 2), 55);
			return face === 'down' ? '#232b17' : face === 'up' ? (t < 0.2 ? '#56662f' : t < 0.75 ? '#465527' : '#374420') : (t < 0.5 ? '#3d4a22' : '#2f3a1c');
		}
		case 'gilt': return face === 'up' ? '#e6d9a6' : '#d2bd7a';   // the pale gold of a shop sign's glyph
		case 'flame': return face === 'up' ? R.flame[0] : R.flame[j >= h - 2 ? 0 : j < 2 ? 2 : 1];
		case 'petal': return R.petal[mod(Math.floor(p[0] / 3) + Math.floor(p[2] / 3), 3) === 0 ? 1 : 0];
		case 'blade': case 'crop': {
			const col = Math.floor(i / 2), tall = Math.max(1, Math.floor(h * (0.45 + hash(col, w, 5) * 0.55))), up = h - 1 - j;
			if (up >= tall || (i % 2 === 1 && hash(col, 3, 8) < 0.45 && up > 2)) return null;
			const r = mat === 'crop' ? R.hay : R.leaf; return r[up >= tall - 2 ? 0 : up < 2 ? 2 : 1];
		}
		case 'ivy': { const col = Math.floor(i / 2), len = Math.floor(h * (0.4 + hash(col, w, 17) * 0.6)); return j >= len ? null : R.leaf[j >= len - 2 ? 0 : mod(col + Math.floor(j / 3), 2) ? 2 : 1]; }
		case 'strata': {   // cliff rock in beds: tan and grey bands with upright cracks
			if (face === 'down') return R.stone[3];
			if (face === 'up') return R.bark[mod(Math.floor(p[0] / 6) + Math.floor(p[2] / 6), 3) === 0 ? 1 : 0];
			const wave = y + Math.floor(hash(Math.floor(a / 7), 2, 21) * 3), bed = Math.floor(wave / 11), r = mod(bed, 3) === 1 ? R.bark : R.stone;
			const crack = mod(a + Math.floor(hash(bed, 4, 21) * 13), 13) === 0 && hash(a, bed, 5) < 0.8;
			return r[mod(wave, 11) === 0 ? 2 : mod(wave, 11) >= 9 ? 0 : crack ? 2 : 1];
		}
		case 'slate': { if (face === 'down') return R.stone[3]; const v = Math.floor(side ? p[1] : p[0] + p[2]), u = Math.floor(side ? a : p[0]) + mod(Math.floor(v / 4), 2) * 3; return ['#477f94', '#3a6a7d', '#2e5564', '#22404c'][mod(v, 4) === 0 || mod(u, 6) === 0 ? 3 : face === 'up' ? 1 : 2]; }
		case 'fall': { if (face === 'down') return R.water[3]; const col = Math.floor((a + 64) / 3), s = mod(Math.floor(p[1] / 6) + Math.floor(hash(col, 1, 23) * 4), 4); return R.water[face === 'up' ? 0 : s === 0 ? 0 : s === 2 ? 2 : 1]; }
		case 'foam': return face === 'up' ? '#8fb6b8' : R.water[j < 2 ? 0 : 1];
		case 'banner': { if (face === 'down') return R.roof[3]; const edge = i < 2 || i >= w - 2 || j >= h - 3; return edge ? R.hay[0] : R.roof[j < 2 ? 0 : 1]; }
		case 'hem': { const tooth = 1 + Math.floor(hash(Math.floor(a / 2), 3, 13) * 3); return j < tooth ? R.leaf[2] : null; }
		default: return R.stone[1];
	}
}

// ---------------------------------------------------------------- build, paint, export
const wait = ms => new Promise(r => setTimeout(r, ms));
const faceW = (F, T, face, u, v) => ({ north: [T[0] - u, T[1] - v, F[2]], south: [F[0] + u, T[1] - v, T[2]], east: [T[0], T[1] - v, T[2] - u], west: [F[0], T[1] - v, F[2] + u], up: [F[0] + u, T[1], F[2] + v], down: [F[0] + u, F[1], T[2] - v] })[face];

async function buildOne(name, spec) {
	newProject(Formats.free); Project.name = name;
	const g = new Group({ name: 'prop', origin: [0, 0, 0] }).init();
	const list = spec.cubes || shapes(name, spec);   // map_kit.js passes its own cubes
	let top = 1;
	const cubes = list.map(([mat, from, to, rot], k) => {
		if (mat === 'blade' || mat === 'crop' || mat === 'hem' || mat === 'ivy') to = [to[0], to[1], from[2]];   // cards have no depth
		top = Math.max(top, to[1]);
		const o = [(from[0] + to[0]) / 2, (from[1] + to[1]) / 2, (from[2] + to[2]) / 2];
		const c = new Cube({ name: mat + '_' + k, from, to, origin: o, rotation: rot || [0, 0, 0] }).init(); c.addTo(g); c.box_uv = false; c.mat = mat; return c;
	});
	const items = [];
	for (const c of cubes) {
		const d = [c.to[0] - c.from[0], c.to[1] - c.from[1], c.to[2] - c.from[2]];
		for (const f in c.faces) {
			const s = ({ north: [d[0], d[1]], south: [d[0], d[1]], east: [d[2], d[1]], west: [d[2], d[1]], up: [d[0], d[2]], down: [d[0], d[2]] })[f];
			const w = Math.round(s[0]), h = Math.round(s[1]);
			if (w < 1 || h < 1) { c.faces[f].texture = null; c.faces[f].uv = [0, 0, 0, 0]; continue; }
			items.push({ c, f, w, h });
		}
	}
	items.sort((a, b) => b.h - a.h || b.w - a.w);
	let widest = Math.max(...items.map(i => i.w)); const area = items.reduce((s, i) => s + i.w * i.h, 0);
	let TW = 64; while (TW < widest || TW * TW < area) TW *= 2;
	let x = 0, y = 0, rowH = 0;
	for (const it of items) { if (x + it.w > TW) { x = 0; y += rowH; rowH = 0; } it.x = x; it.y = y; x += it.w; rowH = Math.max(rowH, it.h); }
	const TH = Math.pow(2, Math.ceil(Math.log2(Math.max(2, y + rowH))));
	Project.texture_width = TW; Project.texture_height = TH;
	const cv = document.createElement('canvas'); cv.width = TW; cv.height = TH; const ctx = cv.getContext('2d'); const img = ctx.createImageData(TW, TH), D = img.data;
	for (const it of items) for (let j = 0; j < it.h; j++) for (let i = 0; i < it.w; i++) {
		const p = faceW(it.c.from, it.c.to, it.f, i + 0.5, j + 0.5); const col = texel(it.c.mat, it.f, p, top, i, j, it.w, it.h);
		if (col === null) continue; const tone = (spec.tone && spec.tone[it.c.mat]) || 1; const k = hex(col).map(v => Math.round(v * tone)), o = ((it.y + j) * TW + it.x + i) * 4; D[o] = k[0]; D[o + 1] = k[1]; D[o + 2] = k[2]; D[o + 3] = 255;
	}
	ctx.putImageData(img, 0, 0);
	const tex = new Texture({ name }).fromDataURL(cv.toDataURL()).add(false);
	for (let t = 0; t < 100 && !(tex.img && tex.img.complete && tex.width === TW); t++) await wait(10);
	tex.uv_width = TW; tex.uv_height = TH;
	for (const it of items) { it.c.faces[it.f].uv = [it.x, it.y, it.x + it.w, it.y + it.h]; it.c.faces[it.f].texture = tex.uuid; }
	Canvas.updateAll(); await wait(30);
	if (spec.keep) return cubes.length;   // left open to look at
	const dir = spec.dir || 'auto';
	const gltf = await Codecs.gltf.compile();
	Blockbench.writeFile(ROOT + 'art/kit/props/' + dir + '/' + name + '.gltf', { content: typeof gltf === 'string' ? gltf : JSON.stringify(gltf), savetype: 'text' });
	Blockbench.writeFile(ROOT + 'workflow/art/sources/props/' + dir + '/' + name + '.bbmodel', { content: Codecs.project.compile(), savetype: 'text' });
	Project.saved = true; await Project.close(true);
	return cubes.length;
}

return async function build(names, specs) {
	const failed = {}; let built = 0, cubes = 0;
	for (const name of names) {
		try { cubes += await buildOne(name, specs[name]); built++; }
		catch (e) { failed[name] = String(e && e.message || e); }
	}
	return { built, cubes, failed };
};
