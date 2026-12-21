extends SceneTree
## Chơi đoạn cuối bằng sự kiện chạm giả: từ màn chương II đi qua cánh đồng, vào trận thủ thành,
## đặt cây, nâng cấp, tung bão qua đủ 5 đợt tới khi thắng, rồi về Gốc Đa.
##   godot --path godot --resolution 1280x720 -s tests/touch_siege.gd -- --nosave

var main: Node
var step := 0
var t := 0.0
var fails := 0
var f: Array
var xp0 := 0
var _waited := 0.0
var _taps: Array[String] = []
var _wave := 1
var _storm := 0.0
var _sub := 0


func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	main.skip_title = true
	root.add_child(main)


func _ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("SAI: ", what)


func _screen(p: Vector2) -> Vector2:
	return p * float(f[0]) + (f[1] as Vector2)


func _at(id: String, hits: Array) -> Vector2:
	for i in range(hits.size() - 1, -1, -1):
		if String(hits[i]["id"]) == id:
			return _screen((hits[i]["rect"] as Rect2).get_center())
	_ok(false, "không thấy nút " + id)
	return Vector2(-1000, -1000)


func _touch(i: int, p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = p
	e.pressed = down
	main._input(e)


## Chạm một nút; "none" là chạm chỗ trống trên bản đồ.
func _tap(id: String, hits: Array) -> void:
	_touch(1, _screen(Vector2(110, 300)) if id == "none" else _at(id, hits), true)
	_touch(1, Vector2.ZERO, false)


## Đợi tới khi đúng; quá hạn thì báo sai và đi tiếp.
func _until(ready: bool, delta: float, limit: float, what: String) -> bool:
	_waited = 0.0 if ready else _waited + delta
	if _waited > limit:
		_ok(false, "chờ quá lâu: " + what)
		_waited = 0.0
		return true
	return ready


func _process(delta: float) -> bool:
	t += delta
	# Cảnh hội thoại chen giữa các màn: chạm cho qua hết, rồi bước kiểm thử tiếp tục như cũ.
	if main.screen == main.Scr.STORY or main._fade_phase != 0:
		if main.screen == main.Scr.STORY and main._fade_phase == 0 and main.story.t > 0.4:
			main.story.press("next")
			main._story_events()
		t = 0.0
		_waited = 0.0
		return false
	f = VillageView.fit(Vector2(main.W, main.H))
	var c: ChaseSim = main.chase
	var s: SiegeSim = main.siege
	var v: VillageSim = main.village
	# Mỗi khung chạm một nút, để vùng chạm kịp vẽ lại.
	if not _taps.is_empty():
		if t < 0.05:
			return false
		t = 0.0
		_tap(_taps.pop_front(), main._ghits)
		return false
	match step:
		0:
			if t < 0.3:
				return false
			main.save.persist = false
			main.save.road_open = true
			main.save.siege_won = false
			xp0 = v.home.xp
			c.open()
			c.mode = "sunrise"
			c.time = 0.0
			main.screen = main.Scr.CHASE
		1:
			if t < 0.3:
				return false
			# Về đích thì tối dần rồi tự ra cánh đồng, không có nút.
		2:
			if not _until(c.mode == "field", delta, 5.0, "tối dần"):
				return false
			_ok(c.mode == "field", "tối dần rồi ra cánh đồng (%s)" % c.mode)
		3:
			# Giữ mũi tên phải: Dế Mèn đi tới chỗ Dế đồng.
			if t < 0.3:
				return false
			_touch(2, _at("right", main._chits), true)
		4:
			# Tới Dế đồng, bấm bàn tay, nghe tin rồi chọn "Mặc kệ" ngay trên đầu cậu: vẫn đứng ở cánh đồng; bấm lần nữa chọn "Chiến" mới vào.
			match _sub:
				0:
					if not _until(c.arrived(), delta, 30.0, "đi tới Dế đồng (%d)" % int(c.x)):
						return false
					_touch(2, Vector2.ZERO, false)
					_ok(main.screen == main.Scr.CHASE and not main.chat.is_open(), "tới Dế đồng không tự mở lời")
					_sub = 1
					return false
				1:
					if t < 0.4:
						return false
					_tap("talk", main._chits)
					_sub = 2
					return false
				2:
					if not _until(main.chat.is_open() and main.chat.t > 0.4, delta, 10.0, "Dế đồng nói trên đầu"):
						return false
					_ok(main.screen == main.Scr.CHASE and main._chathits.filter(func(h: Dictionary) -> bool: return String(h["id"]) in ["c0", "c1", "c2"]).size() == 2, "lời hiện ngay trên bản đồ, không đổi màn, hai nút chọn (%d)" % main._chathits.size())
					_tap("c1", main._chathits)
					_sub = 3
					return false
				3:
					if not _until(c.news and not main.chat.is_open(), delta, 10.0, "chọn Mặc kệ"):
						return false
					if t < 0.6:
						return false
					_ok(c.arrived() and c.field_done == 0.0 and main.screen == main.Scr.CHASE, "chọn Mặc kệ thì vẫn đứng ở cánh đồng, không vào trận")
					_tap("talk", main._chits)
					_sub = 4
					return false
				4:
					if not _until(main.chat.is_open() and main.chat.t > 0.4, delta, 10.0, "Dế đồng hỏi lại"):
						return false
					_tap("c0", main._chathits)
		5:
			if not _until(main.screen == main.Scr.SIEGE, delta, 10.0, "bấm lối Gốc Đa thì vào trận"):
				return false
			if t < 0.3:
				return false
			_ok(main.screen == main.Scr.SIEGE and s.phase == "plan", "vào trận cuối")
			_ok(s.stock == [1, 1, 1], "được tặng đủ ba cây (%s)" % str(s.stock))
			_tap("pause", main._ghits)
		6:
			if t < 0.3:
				return false
			_ok(s.phase == "pause", "chạm tạm dừng")
			_tap("resume", main._ghits)
		7:
			if t < 0.3:
				return false
			_taps.assign(["card4", "spot3", "card5", "spot6", "card3", "spot2", "speed", "wave"])
		8:
			if t < 0.2:
				return false
			_ok(s.wave == 1 and s.speed == 2 and s.stock == [0, 0, 0], "đặt cây, chạy nhanh, gọi đợt 1 (%d, %d, %s)" % [s.wave, s.speed, str(s.stock)])
		9:
			if s.phase == "fight":
				_storm -= delta
				if _storm <= 0.0 and s.storm_wait <= 0.0 and s.army.size() >= 5:
					_storm = 1.0
					_tap("storm", main._ghits)
				if _until(false, delta, 400.0, "giữ hết 5 đợt (đợt %d)" % s.wave):
					quit(1)
				return false
			if s.phase == "plan":
				# Nghỉ giữa hai đợt: trồng Nấm lửa, nâng cấp, gọi đợt tiếp.
				_wave = s.wave + 1
				var spot: int = [0, 0, 8, 5, 0, 9][_wave]
				_taps.assign(["card5", "spot%d" % spot])
				for m in [4, 7, 6, 1]:
					_taps.append_array(["spot%d" % m, "up", "none"])
				_taps.append_array(["none", "wave"])
				return false
		10:
			if t < 0.3:
				return false
			_ok(s.phase == "win" and s.wave == 5, "thắng đủ 5 đợt (%s, đợt %d, cửa %d)" % [s.phase, s.wave, s.hp])
			_ok(s.first_win and main.save.siege_won and v.home.xp == xp0 + 60, "thưởng 60 XP lần đầu (%d -> %d)" % [xp0, v.home.xp])
			_tap("ending", main._ghits)
		11:
			if t < 0.8:
				return false
			_ok(main.screen == main.Scr.ENDING and main.ending.step == "credits", "thắng xong thì xem đoạn kết")
			_tap("skip", main._ehits)
		12:
			# Ăn mừng, đất rung, chú mối bò lên rồi đứng chờ.
			if main.ending.step in EndingSim.WAIT_TAP and main.ending.t >= main.ending.tap_need() + 0.1:
				_touch(0, _screen(Vector2(640, 400)), true)
				_touch(0, Vector2.ZERO, false)
			if not _until(main.ending.step == "plea", delta, 30.0, "tới lời cầu cứu (%s)" % main.ending.step):
				return false
		13:
			if t < 0.8:
				return false
			_touch(0, _screen(Vector2(640, 400)), true)
			_touch(0, Vector2.ZERO, false)
		14:
			if main.ending.step in EndingSim.WAIT_TAP and main.ending.t >= main.ending.tap_need() + 0.1:
				_touch(0, _screen(Vector2(640, 400)), true)
				_touch(0, Vector2.ZERO, false)
			if not _until(main.ending.step == "soon" and main.ending.t > 0.8, delta, 30.0, "tới tên phần II (%s)" % main.ending.step):
				return false
		15:
			if t < 0.3:
				return false
			_tap("leave", main._ehits)
		16:
			if t < 0.3:
				return false
			_ok(main.screen == main.Scr.VILLAGE and v.room == "banyan" and v.msg == "v_cheer", "hết đoạn kết thì về Gốc Đa, cả đội tụ lại mừng")
			main._open_siege()
		17:
			if t < 0.3:
				return false
			s.phase = "win"
			s.first_win = false
			main.queue_redraw()
		18:
			if t < 0.3:
				return false
			_tap("again", main._ghits)
		19:
			if t < 0.3:
				return false
			_ok(s.phase == "plan" and s.wave == 0 and s.hp == 10, "đấu lại từ đầu")
			_taps.assign(["pause"])
		20:
			if t < 0.3:
				return false
			_ok(s.phase == "pause", "tạm dừng giữa trận")
			var has_leave := false
			for h in main._ghits:
				has_leave = has_leave or String(h["id"]) == "leave"
			_ok(not has_leave, "giữa trận không có nút về Gốc Đa")
			# Về hang giữa trận rồi theo lối "Ra Gốc Đa" từ Đồi cỏ quay lại, trận vẫn đang tạm dừng.
			if _sub == 0:
				_tap("home", main._ghits)
				_sub = 1
				t = 0.0
				return false
			if _sub == 1:
				if main.screen != main.Scr.VILLAGE or main._fade_phase != 0:
					return false
				_ok(main.village.siege_wait and main.village.room == "home", "về hang giữa trận")
				main.village.enter("meadow", 640.0)
				_ok(main.village.msg == "v_siege_away", "Đồi cỏ nhắc mọi người đã ra Gốc Đa")
				main.village.press("hand")
				main._village_events()
				_sub = 2
				t = 0.0
				return false
			if main.screen != main.Scr.SIEGE or main._fade_phase != 0:
				return false
			_ok(s.phase == "pause" and not main._siege_held, "ra Gốc Đa thì quay lại đúng trận đang tạm dừng")
			_sub = 0
			_tap("resume", main._ghits)
		21:
			if t < 0.3:
				return false
			_ok(main.screen == main.Scr.SIEGE and s.phase != "pause", "tiếp tục trận")
			print("Cảm ứng thủ thành: ", "OK" if fails == 0 else "%d SAI" % fails)
			quit(1 if fails > 0 else 0)
			return false
	step += 1
	t = 0.0
	_waited = 0.0
	return false
