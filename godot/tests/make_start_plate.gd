extends SceneTree
## Tạo tấm nền "Bắt đầu" không chữ từ nút "Tiếp tục" của họa sĩ: xoá biểu tượng và chữ, lấp bằng màu đỏ lấy từ chính tấm nền.
## godot --headless --path godot -s tests/make_start_plate.gd
func _init() -> void:
	for nm in ["continue", "continue_pressed"]:
		var im := Image.load_from_file("res://art/title/%s.png" % nm)
		im.convert(Image.FORMAT_RGBA8)
		var w := im.get_width()
		var h := im.get_height()
		var out := im.duplicate() as Image
		# Vùng chứa biểu tượng và chữ.
		var x0 := 100
		var x1 := w - 112
		var y0 := 9
		var y1 := 201
		# Mỗi hàng: nội suy ngang giữa cột sạch bên trái và cột sạch bên phải.
		for y in range(y0, y1 + 1):
			var l := _avg(im, 62, 92, y)
			var r := _avg(im, w - 100, w - 70, y)
			for x in range(x0, x1 + 1):
				var t := float(x - x0) / float(x1 - x0)
				var c := l.lerp(r, t)
				# Chỉ lấp pixel còn trong tấm (không đụng viền trong suốt).
				var src := im.get_pixel(x, y)
				if src.a > 0.5:
					# Hoà mép trên/dưới để không thấy vết cắt.
					var e := minf(minf(float(y - y0) * 2.5, float(y1 - y)), minf(float(x - x0), float(x1 - x))) / 22.0
					e = smoothstep(0.0, 1.0, clampf(e, 0.0, 1.0))
					var n := (sin(x * 0.19 + y * 0.07) + sin(x * 0.047 - y * 0.13)) * 0.012
					var cc := Color(clampf(c.r + n, 0, 1), clampf(c.g + n * 0.6, 0, 1), clampf(c.b + n * 0.4, 0, 1), 1.0)
					out.set_pixel(x, y, src.lerp(cc, e))
		out.save_png("res://art/title/%s_blank.png" % nm)
	quit()

func _avg(im: Image, xa: int, xb: int, y: int) -> Color:
	var s := Color(0, 0, 0, 0)
	var n := 0
	for x in range(xa, xb):
		var c := im.get_pixel(x, y)
		if c.a > 0.5:
			s += c
			n += 1
	return s / maxf(1.0, float(n))
