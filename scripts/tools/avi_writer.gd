extends RefCounted
## A Motion-JPEG .avi written frame by frame (capture_clip.gd): video only, no audio. Godot's Movie Maker records from the
## first frame at the project's window size; this one starts and stops where the capture says and takes any frame size.
## Run the game with --fixed-fps so every frame is one 1/fps step whatever the real frame time.

var _file: FileAccess
var _fps := 30
var _size := Vector2i.ZERO
var _quality := 0.92
var _frames := 0
var _index := PackedByteArray()   # idx1 entries
var _riff_size_at := 0
var _total_frames_at := 0
var _length_at := 0
var _movi_at := 0                # where the 'movi' fourcc sits (idx1 offsets count from it)


func open(path: String, size: Vector2i, fps: int, quality := 0.92) -> bool:
	_file = FileAccess.open(path, FileAccess.WRITE)
	if _file == null:
		push_error("avi_writer: cannot write %s (%s)" % [path, error_string(FileAccess.get_open_error())])
		return false
	_size = size
	_fps = fps
	_quality = quality
	_fourcc("RIFF")
	_riff_size_at = _file.get_position()
	_file.store_32(0)
	_fourcc("AVI ")
	_fourcc("LIST")
	_file.store_32(4 + 64 + 12 + 64 + 48)   # 'hdrl' + avih chunk + strl list head + strh chunk + strf chunk
	_fourcc("hdrl")
	_fourcc("avih")
	_file.store_32(56)
	_file.store_32(int(1000000.0 / fps))   # microseconds per frame
	_file.store_32(0)                      # max bytes per second
	_file.store_32(0)                      # padding granularity
	_file.store_32(0x10)                   # AVIF_HASINDEX
	_total_frames_at = _file.get_position()
	_file.store_32(0)                      # total frames, patched on close
	_file.store_32(0)                      # initial frames
	_file.store_32(1)                      # streams
	_file.store_32(size.x * size.y * 3)    # suggested buffer size
	_file.store_32(size.x)
	_file.store_32(size.y)
	for i in 4:
		_file.store_32(0)
	_fourcc("LIST")
	_file.store_32(4 + 64 + 48)
	_fourcc("strl")
	_fourcc("strh")
	_file.store_32(56)
	_fourcc("vids")
	_fourcc("MJPG")
	_file.store_32(0)                      # flags
	_file.store_16(0)                      # priority
	_file.store_16(0)                      # language
	_file.store_32(0)                      # initial frames
	_file.store_32(1)                      # scale
	_file.store_32(fps)                    # rate: rate / scale = fps
	_file.store_32(0)                      # start
	_length_at = _file.get_position()
	_file.store_32(0)                      # length in frames, patched on close
	_file.store_32(size.x * size.y * 3)
	_file.store_32(0xFFFFFFFF)             # quality: default
	_file.store_32(0)                      # sample size
	_file.store_16(0)
	_file.store_16(0)
	_file.store_16(size.x)
	_file.store_16(size.y)
	_fourcc("strf")
	_file.store_32(40)
	_file.store_32(40)                     # BITMAPINFOHEADER size
	_file.store_32(size.x)
	_file.store_32(size.y)
	_file.store_16(1)                      # planes
	_file.store_16(24)                     # bits per pixel
	_fourcc("MJPG")
	_file.store_32(size.x * size.y * 3)
	for i in 4:
		_file.store_32(0)
	_fourcc("LIST")
	_file.store_32(0)                      # movi size, patched on close
	_movi_at = _file.get_position()
	_fourcc("movi")
	return true


func add_frame(img: Image) -> void:
	if _file == null:
		return
	if img.get_size() != _size:
		img.resize(_size.x, _size.y, Image.INTERPOLATE_BILINEAR)
	var jpg := img.save_jpg_to_buffer(_quality)
	var offset := _file.get_position() - _movi_at
	_fourcc("00dc")
	_file.store_32(jpg.size())
	_file.store_buffer(jpg)
	if jpg.size() % 2 == 1:
		_file.store_8(0)
	var entry := StreamPeerBuffer.new()
	entry.put_data("00dc".to_ascii_buffer())
	entry.put_u32(0x10)                    # AVIIF_KEYFRAME
	entry.put_u32(offset)
	entry.put_u32(jpg.size())
	_index.append_array(entry.data_array)
	_frames += 1


func close() -> int:
	if _file == null:
		return 0
	var movi_end := _file.get_position()
	_fourcc("idx1")
	_file.store_32(_index.size())
	_file.store_buffer(_index)
	var end := _file.get_position()
	_file.seek(_movi_at - 4)
	_file.store_32(movi_end - _movi_at)
	_file.seek(_riff_size_at)
	_file.store_32(end - 8)
	_file.seek(_total_frames_at)
	_file.store_32(_frames)
	_file.seek(_length_at)
	_file.store_32(_frames)
	_file.close()
	_file = null
	return _frames


func _fourcc(code: String) -> void:
	_file.store_buffer(code.to_ascii_buffer())
