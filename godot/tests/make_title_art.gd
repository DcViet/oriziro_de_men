extends SceneTree
## Chuyển bộ ảnh màn mở đầu của họa sĩ (thư mục MenGio_Title/ui_title, không đưa vào git) sang art/title: thu nhỏ vừa đủ (khoảng 2 lần cỡ vẽ).
## Chạy: godot --headless --path . -s tests/make_title_art.gd -- <thư mục ui_title>

func _init() -> void:
	var src := OS.get_cmdline_user_args()[0]
	_conv(src, "scene.png", "scene.webp", 1672)
	_conv(src, "logo.png", "logo.png", 954)
	_conv(src, "continue.png", "continue.png", 832)
	_conv(src, "continue_pressed.png", "continue_pressed.png", 832)
	for n in ["journal", "settings"]:
		_conv(src, n + ".png", n + ".png", 364)
		_conv(src, n + "_pressed.png", n + "_pressed.png", 364)
	quit()


func _conv(dir: String, from: String, to: String, w: int) -> void:
	var im := Image.load_from_file(dir + "/" + from)
	if im.get_width() > w:
		im.resize(w, int(round(float(im.get_height()) * w / im.get_width())), Image.INTERPOLATE_LANCZOS)
	var out := "res://art/title/" + to
	if to.ends_with(".webp"):
		im.save_webp(out, false, 0.85)
	else:
		im.save_png(out)
	print(to, " ", im.get_size())
