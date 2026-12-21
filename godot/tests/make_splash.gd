extends SceneTree
## Dựng ảnh khởi động (art/ui/loading.png) từ nền tải game (art/ui/loading_bg.webp) + logo đặt ở LoadView.LOGO, và dải Dế Mèn chạy cho trang web (web/runner.webp).
## Chạy: godot --headless --path . -s tests/make_splash.gd

func _init() -> void:
	var bg := Image.load_from_file("res://art/ui/loading_bg.webp")
	bg.convert(Image.FORMAT_RGBA8)
	bg.resize(1280, 720, Image.INTERPOLATE_LANCZOS)
	var logo := Image.load_from_file("res://art/title/logo.png")
	logo.convert(Image.FORMAT_RGBA8)
	var r := LoadView.LOGO
	logo.resize(int(r.size.x), int(r.size.y), Image.INTERPOLATE_LANCZOS)
	bg.blend_rect(logo, Rect2i(Vector2i.ZERO, logo.get_size()), Vector2i(r.position))
	bg.convert(Image.FORMAT_RGB8)
	bg.save_png("res://art/ui/loading.png")
	# Dải 8 ô Dế Mèn chạy: mỗi ô 256 x 256, một hàng.
	var at := Image.load_from_file("res://art/chase/sprint.png")
	at.convert(Image.FORMAT_RGBA8)
	var strip := Image.create_empty(256 * 8, 256, false, Image.FORMAT_RGBA8)
	for i in 8:
		var cell := at.get_region(Rect2i((i % 4) * 512, (i / 4) * 512, 512, 512))
		cell.resize(256, 256, Image.INTERPOLATE_LANCZOS)
		strip.blit_rect(cell, Rect2i(0, 0, 256, 256), Vector2i(i * 256, 0))
	DirAccess.make_dir_recursive_absolute("res://web")
	strip.save_webp("res://web/runner.webp", true, 0.85)
	print("xong")
	quit()
