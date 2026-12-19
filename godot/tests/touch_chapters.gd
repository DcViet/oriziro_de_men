extends SceneTree
## Thử trang chọn chương bằng chạm giả: chương 1 mở, chương 2 khóa (báo), mở khóa thì vào màn giới thiệu, nút Về hang.
##   godot --path godot --resolution 1280x720 -s tests/touch_chapters.gd

var main: Node
var step := 0
var t := 0.0
var fails := 0


func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	main.skip_title = true
	root.add_child(main)
	main.save.persist = false


func _ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("SAI: ", what)


func _tap(id: String) -> void:
	var f := VillageView.fit(Vector2(main.W, main.H))
	for h in main._cphits:
		if String(h["id"]) == id:
			var p: Vector2 = (h["rect"] as Rect2).get_center() * float(f[0]) + (f[1] as Vector2)
			for down in [true, false]:
				var e := InputEventScreenTouch.new()
				e.index = 0
				e.position = p
				e.pressed = down
				main._input(e)
			return
	_ok(false, "không thấy hàng " + id)


func _process(delta: float) -> bool:
	t += delta
	match step:
		0:
			if t > 0.4:
				main.screen = main.Scr.MAP
				step = 1
				t = 0.0
		1:
			if t > 0.2:
				_ok(main._cphits.size() == Chapters.count() + 1, "có đủ hàng chương và nút Về hang")
				_tap("ch1")
				_ok(main.screen == main.Scr.MAP, "chương 2 còn khóa thì ở lại trang chọn")
				_ok(main.toast_time > 0.0, "có dòng báo khóa")
				main.save.stars[0] = 1
				_tap("ch1")
				_ok(main.screen == main.Scr.INTRO and main.chapter == 1, "mở khóa rồi chạm vào được chương 2")
				main.screen = main.Scr.MAP
				step = 2
				t = 0.0
		2:
			if t > 0.2:
				_tap("ch0")
				_ok(main.screen == main.Scr.INTRO and main.chapter == 0, "chạm chương 1 vào màn giới thiệu")
				main.screen = main.Scr.MAP
				step = 3
				t = 0.0
		3:
			if t > 0.2:
				_tap("home")
				_ok(main.screen == main.Scr.VILLAGE, "Về hang quay lại làng")
				print("Cảm ứng chọn chương: ", "OK" if fails == 0 else "%d SAI" % fails)
				quit(1 if fails > 0 else 0)
	return false
