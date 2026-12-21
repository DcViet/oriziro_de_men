extends SceneTree
## Thử màn mở đầu bằng chạm giả: ba nút hiện ngay trên tranh, vào Cài đặt đổi âm thanh, mở Chính sách, quay lại,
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
				_ok(main.title.page == "menu" and main.title.ready(), "ba nút hiện ngay, không cần chạm nền")
				var ids := []
				for h in main._thits:
					ids.append(String(h["id"]))
				_ok(ids.has("play") and ids.has("diary") and ids.has("settings"), "đủ ba nút: %s" % str(ids))
				for h in main._thits:
					_ok((h["rect"] as Rect2).size.x >= 44.0 and (h["rect"] as Rect2).size.y >= 44.0, "vùng chạm tối thiểu 44: %s" % str(h["id"]))
				_tap("settings")
				step = 2
				t = 0.0
		2:
			if main.title.page == "settings" and main.title.ready() and not main._thits.is_empty() and main._thits[0]["id"] == "sound":
				var s0: bool = main.save.sound
				_tap("sound")
				_ok(main.save.sound != s0, "đổi âm thanh")
				_tap("sound")
				_tap("policy")
				_ok(main.title.page == "policy", "Chính sách nằm trong Cài đặt")
				step = 21
				t = 0.0
			elif t > 3.0:
				_ok(false, "không vào được Cài đặt")
				quit(1)
		21:
			if main.title.ready() and main.title.page == "policy" and not main._thits.is_empty():
				_tap("back")
				_ok(main.title.page == "settings", "Quay lại từ Chính sách thì về Cài đặt")
				step = 22
				t = 0.0
			elif t > 3.0:
				_ok(false, "không mở được trang Chính sách")
				quit(1)
		22:
			if main.title.ready() and main.title.page == "settings" and not main._thits.is_empty():
				_tap("back")
				step = 3
				t = 0.0
			elif t > 3.0:
				_ok(false, "không quay lại Cài đặt")
				quit(1)
		3:
			if main.title.page == "menu" and main.title.ready() and main._thits.size() >= 3:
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
			# Lần đầu chơi có đoạn mở đầu (ông Gió, chiếc khăn đỏ): bỏ qua để vào làng.
			if main.screen == main.Scr.STORY and main.story.id == "prologue" and main._fade_phase == 0:
				main.story.press("skip")
				main._story_events()
				t = 0.0
			elif main.screen == main.Scr.VILLAGE:
				print("Cảm ứng màn mở đầu: ", "OK" if fails == 0 else "%d SAI" % fails)
				quit(1 if fails > 0 else 0)
			elif t > 2.0:
				_ok(false, "không vào được Làng Dế")
				quit(1)
	return false
