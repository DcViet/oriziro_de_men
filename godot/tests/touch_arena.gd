extends SceneTree
## Thử điều khiển cảm ứng ở võ đài bằng sự kiện chạm giả: kéo cần, vừa đi vừa đấm (hai ngón),
## thả cần về giữa, giữ đỡ đòn, chạm chiêu, tạm dừng và về hang.
##   godot --path godot --resolution 1280x720 -s tests/touch_arena.gd -- --nosave

var main: Node
var step := 0
var t := 0.0
var fails := 0
var f: Array
var mark := Vector2.ZERO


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


## Tâm nút theo id, đổi sang tọa độ màn hình.
func _at(id: String) -> Vector2:
	for h in main._dhits:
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


## Cần nổi: chạm chỗ trống bên trái thì cần hiện dưới ngón; đẩy nhẹ đã đi nhanh; kéo xa thì tâm cần trôi theo ngón.
func _floating_stick() -> void:
	var o := Vector2(400, 420)
	_touch(6, _screen(o), true)
	_ok(main._djoy_at.is_equal_approx(o) and main._djoy == Vector2.ZERO, "chạm chỗ trống: cần hiện đúng dưới ngón, chưa đi (%s)" % main._djoy_at)
	_drag(6, _screen(o + Vector2(26, 0)))
	_ok(main._djoy.x > 0.6 and main._djoy.x < 0.8 and absf(main._djoy.y) < 0.01, "đẩy nhẹ nửa vòng đã được hơn nửa tốc độ (%s)" % main._djoy)
	_drag(6, _screen(o + Vector2(200, 0)))
	_ok(main._djoy.is_equal_approx(Vector2(1, 0)) and main._djoy_at.x > o.x + 100.0, "kéo xa thì tâm cần trôi theo ngón (%s)" % main._djoy_at)
	_drag(6, _screen(Vector2(main._djoy_at.x - 30.0, o.y)))
	_ok(main._djoy.x < -0.6, "đổi hướng chỉ cần nhích ngón ngược lại (%s)" % main._djoy)
	_touch(6, Vector2.ZERO, false)
	# Chạm trong vòng ở góc thì vẫn kéo từ vòng đó như trước.
	_touch(6, _screen(DuelView.STICK + Vector2(30, 0)), true)
	_ok(main._djoy_at.is_equal_approx(DuelView.STICK) and main._djoy.x > 0.6, "chạm trong vòng góc thì kéo từ tâm vòng (%s)" % main._djoy_at)
	_touch(6, Vector2.ZERO, false)


func _tap(i: int, id: String) -> void:
	_touch(i, _at(id), true)
	_touch(i, Vector2.ZERO, false)


func _drag(i: int, p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = p
	main._input(e)


func _next() -> void:
	step += 1
	t = 0.0


func _process(delta: float) -> bool:
	t += delta
	var d: DuelSim = main.duel
	f = VillageView.fit(Vector2(main.W, main.H))
	match step:
		0:
			if t > 0.5:
				main.save.persist = false
				main.village.home.grass = 12
				main.village.home.dew = 12
				main.screen = main.Scr.DUEL
				d.level = 5
				d.open_arena()
				_next()
		1:
			if t > 0.2:
				_tap(0, "start")
				_ok(d.page == "fight", "chạm Giao đấu thì vào trận")
				d.delay = 99.0
				_next()
		2:
			if t > 0.2:
				mark = d.pos
				_touch(1, _at("joy"), true)
				_drag(1, _screen(DuelView.STICK + Vector2(0, 120)))
				_touch(2, _at("punch"), true)
				_next()
		3:
			if t > 0.15:
				_ok(main._djoy.is_equal_approx(Vector2(0, 1)), "kéo cần xuống hết cỡ (%s)" % main._djoy)
				_ok(d.action == 3 and d.combo >= 1, "ngón thứ hai giữ nút đấm")
				_touch(2, Vector2.ZERO, false)
				_next()
		4:
			if t > 0.7:
				_ok(d.pos.y > mark.y + 40.0, "giữ cần thì đi xuống (%s -> %s)" % [mark, d.pos])
				_touch(1, Vector2.ZERO, false)
				_next()
		5:
			if t > 0.15:
				mark = d.pos
				_next()
		6:
			if t > 0.2:
				_ok(main._djoy == Vector2.ZERO and d.pos.is_equal_approx(mark), "thả cần thì đứng lại")
				_floating_stick()
				_touch(3, _at("guard"), true)
				_next()
		7:
			if t > 0.2:
				_ok(d.guard and d.energy < 100.0, "giữ khiên thì đỡ đòn, tốn thể lực")
				_touch(3, Vector2.ZERO, false)
				_next()
		8:
			if t > 0.3:
				_ok(not d.guard, "thả khiên")
				_tap(4, "s0")
				_ok(d.action == 0, "chạm chiêu Q")
				_next()
		9:
			if t > 0.2:
				_tap(5, "pause")
				_ok(d.page == "pause", "chạm nút tạm dừng")
				_next()
		10:
			if t > 0.2:
				_tap(6, "resume")
				_ok(d.page == "fight", "tiếp tục")
				_next()
		11:
			if t > 0.2:
				main._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
				_ok(d.page == "pause", "rời ứng dụng thì tự tạm dừng")
				_next()
		12:
			if t > 0.2:
				_tap(7, "ready")
				_next()
		13:
			if t > 0.2:
				_tap(8, "home")
				_ok(main.screen == main.Scr.VILLAGE, "nút Về hang")
				print("Cảm ứng võ đài: ", "OK" if fails == 0 else "%d sai" % fails)
				quit(1 if fails > 0 else 0)
	return false
