extends RefCounted
## The layout rule's diamond (docs/ui/spatial_ui.md 0, owner 2026-11-18): around the member a run screen is about, three slots at
## one distance: two beside the member, one below. W: what you are looking at (a preview). E: who it is for (their profile, or their own panel).
## S: the thing you deal with (the centre panel), straight below the member. Each panel puts its own diamond icon on its slot,
## so the icons always form the same shape and a panel opening, closing or growing never moves another.

enum Slot { NONE, W, E, S }

## Owner, 2026-11-18 ("too wide or too far from the unit"; "the center is too far still"): a true diamond, every slot the
## same short distance from the member, where a profile sits (half a sprite, a gap, half a diamond).
const R := 110.0
## The side panels share a bottom line just under the member: their diamond sits SIDE_DIAMOND_UP above their frame's bottom
## (a profile's: UnitPanel3D.H_BASE / 2), and they grow upward from it. So the centre panel, below, never meets them.
const SIDE_DIAMOND_UP := 68.0
## A side frame is at least a profile tall, so its diamond fits.
const SIDE_MIN_H := 136.0
## Tallest a side frame should be, so it fits above the member on screen.
const SIDE_MAX_H := 280.0
const MARGIN := 8.0

## The whole diamond moves up by this when the centre panel would run off the screen's bottom, so it keeps its shape
## instead of one panel being pushed into another. The centre panel sets it; the side panels read it.
static var shift_y := 0.0

## Where `slot`'s diamond centre goes, for the member at screen point `m` (shift_y already added).
static func point(m: Vector2, slot: int) -> Vector2:
	match slot:
		Slot.W:
			return m + Vector2(-R, 0.0)
		Slot.E:
			return m + Vector2(R, 0.0)
		Slot.S:
			return m + Vector2(0.0, R)
	return m

## The member's screen point for this frame: projected, slid with the pixel snap, lifted by the shared shift.
static func member_point(camera: Camera3D, world: Vector3, slide: Vector2) -> Vector2:
	return camera.unproject_position(world) - slide + Vector2(0.0, shift_y)

## The centre panel, whose diamond is at `diamond_y` and whose bottom is `bottom` (both before the shift), on a screen
## `vp_h` tall: how far the diamond must rise so that bottom stays on screen. Never below 0.
static func fit_shift(bottom: float, vp_h: float) -> float:
	return minf(0.0, vp_h - MARGIN - bottom)

## The camera's aim point for the diamond: it was set `offset` from the member with the camera at `framed_yaw`. At `yaw` it
## has turned round the member by the same angle, so the member stays put on screen while the camera turns (owner,
## 2026-11-18: "it does not look seamless"; an aim fixed for one direction pushed the diamond off the unit after a turn).
static func home_at(member: Vector3, offset: Vector3, framed_yaw: float, yaw: float) -> Vector3:
	return member + offset.rotated(Vector3.UP, deg_to_rad(yaw - framed_yaw))
