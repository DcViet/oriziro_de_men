extends SceneTree
## Chơi Lối về Chợ Lá bằng sự kiện chạm giả: từ Gốc Đa đi sang, giữ mũi tên đi qua chợ, đi tới ba nút tơ
## và bấm bàn tay, chọn lời, vừa kéo cần vừa đấm (hai ngón), tạm dừng, thắng trận, lại chỗ đoàn
## khách, dẫn họ đi, nhận XP rồi về Gốc Đa.
##   godot --path godot --resolution 1280x720 -s tests/touch_road.gd -- --nosave

var main: Node
var step := 0
var t := 0.0
var fails := 0
var f: Array
var mark := Vector2.ZERO
var xp0 := 0


func _has_role(role: String) -> bool:
	return main._has_role(role)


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


## Tâm nút theo id (nút nằm trên cùng), đổi sang tọa độ màn hình.
func _at(id: String, hits: Array) -> Vector2:
	for i in range(hits.size() - 1, -1, -1):
		var h: Dictionary = hits[i]
		if String(h["id"]) == id:
			var c: Vector2 = h["circle"] if h.has("circle") else (h["rect"] as Rect2).get_center()
			return _screen(c)
	_ok(false, "không thấy nút " + id)
	return Vector2(-1000, -1000)


func _touch(i: int, p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = p
	e.pressed = down
	main._input(e)


func _tap(id: String) -> void:
	_touch(1, _at(id, main._rhits), true)
	_touch(1, Vector2.ZERO, false)


func _drag(i: int, p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = p
	main._input(e)


## Kéo cần (ngón 0 đang giữ) về phía `to`; trả về true khi đã tới.
func _steer(to: Vector2, near: float) -> bool:
	var r: RoadSim = main.road
	if r.pos.distance_to(to) <= near:
		_drag(0, _screen(DuelView.STICK))
		return true
	_drag(0, _screen(DuelView.STICK + (to - r.pos).normalized() * 62.0))
	return false


func _grab() -> void:
	_touch(0, _at("joy", main._rhits), true)


## Đợi tới khi `ready` đúng; quá `limit` giây thì báo sai và đi tiếp.
var _waited := 0.0
var _elapsed := 0.25

func _until(ready: bool, limit: float, what: String) -> bool:
	if ready:
		_waited = 0.0
		return true
	_waited += _elapsed
	if _waited > limit:
		_ok(false, "chờ quá lâu: " + what)
		_waited = 0.0
		return true
	return false


func _process(delta: float) -> bool:
	t += delta
	# Cảnh hội thoại chen giữa các màn: chạm cho qua hết, rồi bước kiểm thử tiếp tục như cũ.
	if main.screen == main.Scr.STORY or main._fade_phase != 0:
		if main.screen == main.Scr.STORY and main._fade_phase == 0 and main.story.t > 0.4:
			main.story.press("next" if main.story.choices().is_empty() else "c0")
			main._story_events()
		t = 0.0
		_waited = 0.0
		return false
	var wait := 0.25
	# Lúc đang lái thì chỉnh cần liên tục cho khỏi đi quá.
	if step in [5, 6, 7, 8, 9, 26, 29, 30, 31]:
		wait = 0.03
	if t < wait:
		return false
	_elapsed = wait
	t = 0.0
	f = VillageView.fit(Vector2(main.W, main.H))
	var r: RoadSim = main.road
	var v: VillageSim = main.village
	match step:
		0:
			main.save.persist = false
			main.save.road_open = false
			main.save.duel_won.assign([true, true, true, true])
			v.enter("field", 1000.0)
			v.home.grass = 10
			v.home.dew = 10
			main.screen = main.Scr.VILLAGE
		1:
			for h in main._vhits:
				if String(h["id"]) == "edge-right":
					_touch(0, _screen((h["rect"] as Rect2).get_center()), true)
					_touch(0, Vector2.ZERO, false)
		2:
			if not _until(main.screen == main.Scr.ROAD, 3.0, "chạm mũi tên phải sang Chợ Lá"):
				return false
			_ok(r.mode == "market", "vào màn ở chợ (%s)" % r.mode)
			_touch(0, Vector2.ZERO, false)
		3:
			# Giữ mũi tên trái rồi trượt ngón sang mũi tên phải.
			mark = r.pos
			_touch(0, _at("left", main._rhits), true)
		4:
			_ok(r.pos.x < mark.x and r.pos.y == RoadSim.MARKET_Y, "giữ mũi tên trái thì đi lùi (%s)" % str(r.pos))
			_drag(0, _at("right", main._rhits))
		5:
			# Đi tới gần chị Phấn (không tự bị chặn), chạm vào chị để nhận việc, rồi chạm cổng Dốc nhện.
			if r.mode == "market" and not r.asked and r.pos.x >= RoadSim.ASK_AT + 5.0:
				_touch(0, Vector2.ZERO, false)
				_tap("talk")
			elif r.mode == "market" and r.asked:
				_tap("enter")
			if not _until(r.mode == "road", 25.0, "qua chợ rồi vào dốc nhện bằng cổng của chị Phấn"):
				return false
			_ok(r.asked, "đã nhận việc ở chợ trước khi lên dốc")
			_ok(not _has_role("right"), "hết chợ thì nhả mũi tên")
		6:
			var has_joy := false
			for h in main._rhits:
				has_joy = has_joy or String(h["id"]) == "joy"
			if not has_joy:
				return false
			if not _has_role("joy"):
				_grab()
			_steer(RoadSim.WEB_AT, 5.0)
			if not _until(r.mode == "trap", 6.0, "tới bẫy"):
				return false
		7:
			if not _until(_steer(RoadSim.KNOTS[2], 30.0), 8.0, "tới nút 3"):
				return false
			_tap("use")
		8:
			_ok(r.knots == [0, 1], "bấm bàn tay tháo đúng nút đang đứng (%s)" % str(r.knots))
			if not _until(_steer(RoadSim.KNOTS[0], 30.0), 8.0, "tới nút 1"):
				return false
			_tap("use")
		9:
			if not _until(_steer(RoadSim.KNOTS[1], 30.0), 8.0, "tới nút 2"):
				return false
			_tap("use")
			_touch(0, Vector2.ZERO, false)
		10:
			if not _until(r.mode == "talk", 3.0, "nhện nhảy ra"):
				return false
		11, 12, 13:
			_tap("next")
		14:
			_ok(r.page == 3, "tới trang chọn lời (%d)" % r.page)
			_tap("dare")
		15:
			_tap("next")
		16:
			_tap("next")
		17:
			_ok(r.mode == "live" and r.enemies.size() == 3 and r.charge == 50, "vào trận, thách đấu được 50 nộ (%s)" % r.mode)
			mark = r.pos
			_touch(0, _at("joy", main._rhits), true)
			_drag(0, _screen(DuelView.STICK + Vector2(62, 0)))
			_touch(1, _at("punch", main._rhits), true)
		18:
			_ok(main._djoy.x > 0.9, "kéo cần sang phải (%s)" % str(main._djoy))
			_ok(bool(main._rheld.get("punch", false)), "ngón thứ hai giữ đấm cùng lúc")
			_ok(r.pos != mark or r.action >= 0, "Dế Mèn đi hoặc đang đấm")
			_touch(0, Vector2.ZERO, false)
			_touch(1, Vector2.ZERO, false)
		19:
			_ok(main._djoy == Vector2.ZERO, "thả cần thì về giữa")
			_tap("pause")
		20:
			_ok(r.mode == "pause", "chạm đồng hồ thì tạm dừng (%s)" % r.mode)
			_tap("resume")
		21:
			_ok(r.mode == "live", "tiếp tục")
			for u in r.enemies:
				u["hp"] = 0
		22:
			_ok(r.wave == 2 and r.enemies.size() == 1, "hết lính thì nhện chúa ra")
			for u in r.enemies:
				u["hp"] = 0
		23:
			_ok(r.mode == "free", "hạ nhện chúa (%s)" % r.mode)
			xp0 = v.home.xp
			_grab()
		24, 25:
			pass
		26:
			if not _until(_steer(r.followers[3], 70.0), 8.0, "lại chỗ đoàn khách"):
				return false
			_tap("use")
			_touch(0, Vector2.ZERO, false)
		27:
			_ok(r.mode == "talk" and r.page == 6, "bấm bàn tay thì báo tin (%s)" % r.mode)
			_tap("next")
			_tap("next")
		28:
			_ok(r.mode == "cross", "dẫn đoàn đi (%s)" % r.mode)
			_grab()
		29:
			if not _until(_steer(Vector2(900, 300), 25.0), 8.0, "ra lối trên"):
				return false
		30:
			if not _until(_steer(Vector2(1040, 200), 25.0), 8.0, "lên lối trên"):
				return false
		31:
			_steer(Vector2(1200, 90), 5.0)
			if not _until(r.mode == "won", 8.0, "hết lối"):
				return false
			_touch(0, Vector2.ZERO, false)
		32:
			_ok(r.first_win and main.save.road_open and v.road_open, "ghi huy chương Người mở lối")
			_ok(v.home.xp == xp0 + 40, "thưởng 40 XP lần đầu (%d -> %d)" % [xp0, v.home.xp])
			_tap("leave")
		33:
			if not _until(main.screen == main.Scr.VILLAGE, 3.0, "về Cánh đồng"):
				return false
			_ok(main.screen == main.Scr.VILLAGE and v.room == "field" and v.x > 1000.0, "về lại Cánh đồng, gần mép Chợ Lá")
			print("Cảm ứng Chợ Lá: ", "OK" if fails == 0 else "%d SAI" % fails)
			quit(1 if fails > 0 else 0)
	step += 1
	return false
