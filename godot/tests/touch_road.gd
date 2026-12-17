extends SceneTree
## Chơi Lối về Chợ Lá bằng sự kiện chạm giả: từ Gốc Đa đi sang, qua chợ, chạm ba nút tơ, chọn lời,
## kéo cần và giữ đấm (hai ngón), tạm dừng, thắng trận, nhận XP rồi về Gốc Đa.
##   godot --path godot --resolution 1280x720 -s tests/touch_road.gd -- --nosave

var main: Node
var step := 0
var t := 0.0
var fails := 0
var f: Array
var mark := Vector2.ZERO
var xp0 := 0


func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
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


## Đợi tới khi `ready` đúng; quá `limit` giây thì báo sai và đi tiếp.
var _waited := 0.0

func _until(ready: bool, limit: float, what: String) -> bool:
	if ready:
		_waited = 0.0
		return true
	_waited += 0.25
	if _waited > limit:
		_ok(false, "chờ quá lâu: " + what)
		_waited = 0.0
		return true
	return false


func _process(delta: float) -> bool:
	t += delta
	if t < 0.25:
		return false
	t = 0.0
	f = VillageView.fit(Vector2(main.W, main.H))
	var r: RoadSim = main.road
	var v: VillageSim = main.village
	match step:
		0:
			main.save.persist = false
			main.save.road_open = false
			v.enter("banyan", 1225.0)
			main.screen = main.Scr.VILLAGE
		1:
			for h in main._vhits:
				if String(h["id"]) == "right":
					_touch(0, _screen((h["rect"] as Rect2).get_center()), true)
		2:
			if not _until(main.screen == main.Scr.ROAD, 3.0, "đi sang Chợ Lá"):
				return false
			_ok(r.mode == "market", "vào màn ở chợ (%s)" % r.mode)
			_touch(0, Vector2.ZERO, false)
		3:
			_tap("go")
		4:
			if not _until(r.mode == "road", 6.0, "đi qua chợ"):
				return false
		5:
			_tap("go")
		6:
			if not _until(r.mode == "trap", 4.0, "tới bẫy"):
				return false
		7:
			_tap("knot2")
		8:
			_tap("knot0")
		9:
			_ok(r.knots == [1], "chạm đúng nút tơ nào thì tháo nút đó (%s)" % str(r.knots))
			_tap("knot1")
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
			_tap("report")
		24:
			_tap("next")
		25:
			_tap("next")
		26:
			if not _until(r.mode == "won", 5.0, "đoàn khách đi qua"):
				return false
		27:
			_ok(r.first_win and main.save.road_open and v.road_open, "ghi huy chương Người mở lối")
			_ok(v.home.xp == xp0 + 40, "thưởng 40 XP lần đầu (%d -> %d)" % [xp0, v.home.xp])
			_tap("leave")
		28:
			_ok(main.screen == main.Scr.VILLAGE and v.room == "banyan", "về lại Gốc Đa")
			print("Cảm ứng Chợ Lá: ", "OK" if fails == 0 else "%d SAI" % fails)
			quit(1 if fails > 0 else 0)
	step += 1
	return false
