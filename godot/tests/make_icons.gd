extends SceneTree
## Dựng bộ icon từ icon gốc 1024 x 1024 của họa sĩ (MenGio_PhanChieu_V2.zip, iOS/AppIcon.appiconset/MenGio_1024.png):
##   godot --headless --path godot -s tests/make_icons.gd -- <đường dẫn MenGio_1024.png>
## Ra godot/icons: icon_1024 (iOS, không trong suốt), icon_512 (biểu tượng dự án), playstore_512, icon_192 (Android cũ),
## adaptive_background_432 (nền: màu giấy kem) và adaptive_foreground_432 (icon thu nhỏ vào vùng an toàn, bo góc nhẹ).

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var src := Image.load_from_file(a[0])
	src.convert(Image.FORMAT_RGB8)
	src.save_png("res://icons/icon_1024.png")
	for p in [["icon_512", 512], ["playstore_512", 512], ["icon_192", 192]]:
		var im := src.duplicate() as Image
		im.resize(int(p[1]), int(p[1]), Image.INTERPOLATE_LANCZOS)
		im.save_png("res://icons/%s.png" % p[0])
	# Nền thích ứng: màu giấy kem lấy từ mép icon (lớp nổi che gần hết).
	var paper := src.get_pixel(6, 300)
	var bg := Image.create_empty(432, 432, false, Image.FORMAT_RGB8)
	bg.fill(paper)
	bg.save_png("res://icons/adaptive_background_432.png")
	# Lớp nổi: icon 294 điểm ở giữa (vùng an toàn của icon thích ứng), bo góc 40.
	var side := 294
	var fg := src.duplicate() as Image
	fg.resize(side, side, Image.INTERPOLATE_LANCZOS)
	fg.convert(Image.FORMAT_RGBA8)
	var r := 40.0
	for y in side:
		for x in side:
			var dx := maxf(maxf(r - x, x - (side - 1 - r)), 0.0)
			var dy := maxf(maxf(r - y, y - (side - 1 - r)), 0.0)
			var d := sqrt(dx * dx + dy * dy)
			var c := fg.get_pixel(x, y)
			c.a = clampf(r - d + 0.5, 0.0, 1.0)
			fg.set_pixel(x, y, c)
	var canvas := Image.create_empty(432, 432, false, Image.FORMAT_RGBA8)
	canvas.blit_rect(fg, Rect2i(0, 0, side, side), Vector2i((432 - side) / 2, (432 - side) / 2))
	canvas.save_png("res://icons/adaptive_foreground_432.png")
	print("xong")
	quit()
