extends RefCounted
## Step 5c-3: headroom check. Static, no state, no class_name (use preload). Reads the finished voxel world, changes nothing.
## Rule: every walkable path voxel column has Cfg.HEADROOM_VOX AIR voxels directly above its floor voxel. Walkable = every column of the path plan
## whose floor voxel is the planned ROAD / TRAIL voxel (columns skipped by the voxel terrain, e.g. on a ledge strip, are not checked), plus the
## centre line of every bridge deck (the rails and posts on the outer columns are the bridge itself). Stairs are cut into the higher ground, so the
## columns of a trench or a tunnel (3 air voxels) pass by construction; this catches a prop, a bush or a roof that ends up too low.
const Cfg = preload("res://data/world/overworld_paths.gd")
const PathVoxScript = preload("res://scripts/world/overworld_pathvox.gd")


## Rule violations, at most `limit` messages (the count is always exact in the last line when over the limit). `bridges` may be null.
@warning_ignore("integer_division")
static func check(world: VoxelWorld, base_vox: int, pathvox: RefCounted, bridges: RefCounted = null, limit: int = 40) -> Array[String]:
	var bad: Array[String] = []
	var n := 0
	var cols: PackedInt32Array = pathvox.cols
	var stride: int = PathVoxScript.STRIDE
	for k in range(0, cols.size(), stride):
		var vx := cols[k]
		var vz := cols[k + 1]
		var y0 := base_vox + cols[k + 2]
		if world.get_voxel(vx, y0 - 1, vz) != cols[k + 3]:
			continue
		for y in range(y0, y0 + Cfg.HEADROOM_VOX):
			if world.get_voxel(vx, y, vz) != VoxelWorld.AIR:
				n += 1
				if bad.size() < limit:
					bad.append("headroom: column (%d,%d) floor %d blocked at +%d by material %d" % [vx, vz, cols[k + 2], y - y0, world.get_voxel(vx, y, vz)])
				break
	if bridges != null:
		var cv: int = pathvox.cell_vox
		for b in bridges.bridges:
			if bool(b["ford"]) or bool(b["reused"]):
				continue
			var deck: int = b["deck"]
			for c: Vector2i in b["cells"]:
				var vx: int = (c.x - int(bridges.x0)) * cv + cv / 2
				var vz: int = (c.y - int(bridges.z0)) * cv + cv / 2
				for dx in range(-1, 1):
					for dz in range(-1, 1):
						if world.get_voxel(vx + dx, base_vox + deck - 1, vz + dz) != OverworldVoxel.PLANK:
							continue
						for y in range(base_vox + deck, base_vox + deck + Cfg.HEADROOM_VOX):
							if world.get_voxel(vx + dx, y, vz + dz) != VoxelWorld.AIR:
								n += 1
								if bad.size() < limit:
									bad.append("headroom: bridge %d -> %d cell (%d,%d) blocked above the deck" % [b["from_id"], b["to_id"], c.x, c.y])
								break
	if n > bad.size():
		bad.append("headroom: %d blocked columns in all" % n)
	return bad
