extends SceneTree
## Dựng nền "phòng trống" tạm cho các phòng chưa có tranh: lấy nửa trái của nền phòng nhạc (tường
## trống, không có đồ, không có thang) rồi lật đối xứng sang phải. Xóa file và chạy lại khi cần.
##   godot --headless --path godot -s ../tools/art/make_plain_room.gd

const SRC := "res://art/village/bg/music.webp"
const OUT := "res://art/village/bg/plain.webp"
## Hết phần trái giữ nguyên, và dải tường sạch dùng để lấp khoảng giữa (theo ảnh rộng 1672).
const KEEP := 636
const STRIP := 190


func _initialize() -> void:
	var src: Image = (load(SRC) as Texture2D).get_image()
	src.decompress()
	src.convert(Image.FORMAT_RGBA8)
	var w := src.get_width()
	var h := src.get_height()
	var out := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for x in w:
		var sx := mini(x, w - 1 - x)
		if sx >= KEEP:
			var k := mini(x - KEEP, w - 1 - KEEP - x)
			# Đi tới đi lui trong dải tường sạch để không lộ đường nối.
			var p := k % (STRIP * 2)
			sx = KEEP - 1 - (p if p < STRIP else STRIP * 2 - 1 - p)
		out.blit_rect(src, Rect2i(sx, 0, 1, h), Vector2i(x, 0))
	out.save_webp(ProjectSettings.globalize_path(OUT), true, 0.9)
	print("đã ghi ", OUT, " ", out.get_size())
	quit()
