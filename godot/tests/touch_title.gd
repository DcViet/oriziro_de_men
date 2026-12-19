extends SceneTree
## Thử màn mở đầu bằng chạm giả: chạm nền thì mở trang nhật ký, vào Cài đặt đổi âm thanh, quay lại,
## bấm Bắt đầu/Tiếp tục thì tối dần rồi vào Làng Dế.
##   godot --path godot --resolution 1280x720 -s tests/touch_title.gd

var main: Node
var step := 0
var t := 0.0
var fails := 0
var f: Array


func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	main.save.persist = false


func _ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("SAI: ", what)


func _tap_at(p: Vector2) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 0
	e.position = p
	e.pressed = true
	main._input(e)
	var u := InputEventScreenTouch.new()
	u.index = 0
	u.position = p
	u.pressed = false
	main._input(u)


func _tap(id: String) -> void:
	for h in main._thits:
		if String(h["id"]) == id:
			_tap_at((h["rect"] as Rect2).get_center() * float(f[0]) + (f[1] as Vector2))
			return
	_ok(false, "không thấy nút " + id)


func _process(delta: float) -> bool:
	t += delta
	f = VillageView.fit(Vector2(main.W, main.H))
	match step:
		0:
			if t > 0.3:
				_ok(main.screen == main.Scr.TITLE, "mở game vào màn mở đầu")
				_ok(not main.title.open, "chưa mở trang nhật ký")
				_tap_at(Vector2(300, 300))
				step = 1
		1:
			if main.title.ready() and main._thits.size() >= 3:
				_tap("settings")
				step = 2
				t = 0.0
			elif t > 6.0:
				_ok(false, "trang nhật ký không mở")
				quit(1)
		2:
			if main.title.page == "settings" and not main._thits.is_empty() and main._thits[0]["id"] == "sound":
				var s0: bool = main.save.sound
				_tap("sound")
				_ok(main.save.sound != s0, "đổi âm thanh")
				_tap("sound")
				_tap("back")
				step = 3
				t = 0.0
			elif t > 3.0:
				_ok(false, "không vào được Cài đặt")
				quit(1)
		3:
			if main.title.page == "menu" and main._thits.size() >= 3:
				_tap("play")
				step = 4
				t = 0.0
			elif t > 3.0:
				_ok(false, "không quay lại menu")
				quit(1)
		4:
			if main._fade_phase == 1:
				step = 5
				t = 0.0
			elif t > 1.0:
				_ok(false, "bấm vào game mà không tối dần")
				quit(1)
		5:
			if main.screen == main.Scr.VILLAGE:
				print("Cảm ứng màn mở đầu: ", "OK" if fails == 0 else "%d SAI" % fails)
				quit(1 if fails > 0 else 0)
			elif t > 2.0:
				_ok(false, "không vào được Làng Dế")
				quit(1)
	return false
