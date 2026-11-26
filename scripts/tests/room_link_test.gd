extends SceneTree
## godot --headless --path . -s res://scripts/tests/room_link_test.gd  Expect FAILS 0.
## Seamless world (docs/decisions/2026-11-14-seamless-world.md): exit direction, path corridor, next-room offset, recentre.
const RoomLink = preload("res://scripts/explore/room_link.gd")

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_direction()
	_test_corridor()
	_test_offset()
	_test_recentre()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _test_direction() -> void:
	var size := Vector2i(10, 10)
	_check("east strip faces +x", RoomLink.exit_direction([Vector2i(9, 4), Vector2i(9, 5)], size) == Vector2i(1, 0))
	_check("north strip faces -y", RoomLink.exit_direction([Vector2i(3, 0), Vector2i(4, 0)], size) == Vector2i(0, -1))
	_check("west strip faces -x", RoomLink.exit_direction([Vector2i(0, 2)], size) == Vector2i(-1, 0))
	_check("south strip faces +y", RoomLink.exit_direction([Vector2i(5, 9)], size) == Vector2i(0, 1))

func _test_corridor() -> void:
	var cells := RoomLink.corridor_cells([Vector2i(9, 4), Vector2i(9, 5)], Vector2i(1, 0), 6)
	_check("2-wide strip gives a 2-wide corridor of 6 (got %d cells)" % cells.size(), cells.size() == 12)
	_check("corridor starts right outside the room", cells[0].x == 10 and cells[1].x == 10)
	_check("corridor ends 6 cells out", cells[10].x == 15 and cells[11].x == 15)
	var inside := false
	for c in cells:
		if c.x < 10:
			inside = true
	_check("no corridor cell inside the room", not inside)
	var one := RoomLink.corridor_cells([Vector2i(3, 0)], Vector2i(0, -1), 4)
	_check("1-wide strip gives 4 cells, last at y=-4", one.size() == 4 and one[3] == Vector2i(3, -4))
	var wide := RoomLink.corridor_cells([Vector2i(0, 2), Vector2i(0, 3), Vector2i(0, 4), Vector2i(0, 5)], Vector2i(-1, 0), 2)
	_check("4-wide strip gives the middle pair (rows 3 and 4)", wide.size() == 4 and wide[0] == Vector2i(-1, 3) and wide[1] == Vector2i(-1, 4))

func _test_offset() -> void:
	_check("entrance middle lands one past the path end", RoomLink.room_offset(Vector2i(15, 4), Vector2i(1, 0), [Vector2i(0, 7), Vector2i(0, 8)]) == Vector2i(16, -3))
	_check("unsorted entrance gives the same offset", RoomLink.room_offset(Vector2i(15, 4), Vector2i(1, 0), [Vector2i(0, 8), Vector2i(0, 7)]) == Vector2i(16, -3))

func _test_recentre() -> void:
	var off := Vector2i(16, -3)
	_check("recentre undoes the offset", RoomLink.recentre_shift(off) == Vector2i(-16, 3))
	var cell := Vector2i(16, 4) + RoomLink.recentre_shift(off)
	_check("entrance middle after recentre is its own local cell", cell == Vector2i(0, 7))
