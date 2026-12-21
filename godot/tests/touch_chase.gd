extends SceneTree
## Chơi đoạn đuổi bắt bằng sự kiện chạm giả: từ chợ sang, chạy né hết đường tới chương II, chơi
## lại rồi để vấp 3 lần, leo 12 bậc bằng hai ngón, về Gốc Đa.
##   godot --path godot --resolution 1280x720 -s tests/touch_chase.gd -- --nosave

const ClimbBot := preload("res://tests/climb_bot.gd")

var main: Node
var step := 0
var t := 0.0
var fails := 0
var f: Array
var xp0 := 0
var _waited := 0.0
var _arrow := ""
var _ducking := false
var _ledge := -1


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
		var h: Dictionary = hits[i]
		if String(h["id"]) == id:
			return _screen((h["circle"] as Vector2) if h.has("circle") else (h["rect"] as Rect2).get_center())
	_ok(false, "không thấy nút " + id)
	return Vector2(-1000, -1000)


func _touch(i: int, p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = p
	e.pressed = down
	main._input(e)


func _tap(id: String, hits: Array) -> void:
	_touch(1, _at(id, hits), true)
	_touch(1, Vector2.ZERO, false)


## Đợi tới khi đúng; quá hạn thì báo sai và đi tiếp.
func _until(ready: bool, delta: float, limit: float, what: String) -> bool:
	_waited = 0.0 if ready else _waited + delta
	if _waited > limit:
		_ok(false, "chờ quá lâu: " + what)
		_waited = 0.0
		return true
	return ready


var _walk_x0 := -1.0


func _duck(on: bool) -> void:
	if on == _ducking:
		return
	_ducking = on
	_touch(0, _at("duck", main._chits) if on else Vector2.ZERO, on)


## Một khung hình khi chạy: giữ cúi trước ong, chạm nhảy trước quả gai.
func _play_run() -> void:
	var c: ChaseSim = main.chase
	var k := c.next_obstacle()
	var gap := ChaseSim.obstacle_x(k) - c.d - ChaseSim.HERO_X if k >= 0 else 2000.0
	var high := k >= 0 and ChaseSim.is_high(k)
	_duck(high and gap < 215.0)
	if k >= 0 and not high and gap > 0.0 and gap < 160.0 and c.ground:
		_tap("jump", main._chits)


## Ngón 0 giữ mũi tên, ngón 1 chạm nhảy khi chắc đáp được (bậc trượt tới, Lão Chả đi vắng).
func _play_climb() -> void:
	var c: ChaseSim = main.chase
	if c.ground:
		_ledge = -1
		if ClimbBot.can_jump(c, c.level + 1):
			_ledge = c.level + 1
			_tap("jump", main._chits)
	var goal := _ledge if _ledge >= 0 else c.level
	var keys := ClimbBot.steer(c, goal)
	var want := "left" if keys["left"] else ("right" if keys["right"] else "")
	if want == _arrow:
		return
	if want == "":
		_touch(0, Vector2.ZERO, false)
	elif _arrow == "":
		_touch(0, _at(want, main._chits), true)
	else:
		var e := InputEventScreenDrag.new()
		e.index = 0
		e.position = _at(want, main._chits)
		main._input(e)
	_arrow = want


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
	var v: VillageSim = main.village
	match step:
		0:
			if t < 0.3:
				return false
			main.save.persist = false
			main.save.road_open = true
			main.save.chase_done = false
			v.road_open = true
			v.enter("banyan", 1225.0)
			main.road.passed = true
			main.road.asked = true
			main.road.open()
			main.screen = main.Scr.ROAD
		1:
			if t < 0.3:
				return false
			xp0 = v.home.xp
			_tap("onward", main._rhits)
		2:
			if t < 0.3:
				return false
			_ok(main.screen == main.Scr.CHASE and c.mode == "free", "từ chợ sang đoạn đuổi bắt, dạo tự do (%s)" % c.mode)
			# Không có bảng bắt đầu: giữ mũi tên phải một lúc, Dế Mèn đi theo.
			if _walk_x0 < 0.0:
				_walk_x0 = c.base
				_touch(0, _at("right", main._chits), true)
			if not _until(c.base > _walk_x0 + 80.0, delta, 3.0, "đi phải bằng cảm ứng (nền trượt, Mèn đứng một chỗ)"):
				return false
			_touch(0, Vector2.ZERO, false)
		3:
			# Lời cảnh báo người chơi bấm tiếp (chạm thẻ thoại); đọc xong Lão Chả mới lượn rồi sà xuống.
			if c.warn_wait() and c.line_age > ChaseSim.TAP_WAIT + 0.1:
				_tap("next", main._chits)
			if not _until(c.mode == "run", delta, 30.0, "bấm tiếp lời cảnh báo, Lão Chả lượn rồi sà xuống, vào chạy"):
				return false
			_ok(c.d < 60.0, "vào chạy sau khi đọc xong lời (%s)" % c.mode)
			_tap("pause", main._chits)
		4:
			if t < 0.3:
				return false
			_ok(c.paused, "chạm nút tạm dừng")
			_tap("resume", main._chits)
		5:
			if c.mode == "run":
				_play_run()
			if c.esc_wait() and c.line_age > ChaseSim.TAP_WAIT + 0.1:
				_tap("next", main._chits)
			if not _until(c.mode == "field", delta, 60.0, "chạy tới đích, tối dần sang cánh đồng"):
				return false
			_duck(false)
			_ok(c.miss == 0, "né hết vật cản bằng chạm (vấp %d)" % c.miss)
			_ok(c.first_win and main.save.chase_done and v.home.xp == xp0 + 40, "thưởng 40 XP lần đầu (%d -> %d)" % [xp0, v.home.xp])
		6:
			if t < 0.3:
				return false
			main._open_chase()
		7:
			if not _until(c.mode == "run", delta, 12.0, "mở lại, tự chạy"):
				return false
		8:
			if not _until(c.mode == "climb", delta, 30.0, "vấp 3 lần xuống hang"):
				return false
			_ok(c.miss == 3, "bị gắp sau 3 lần vấp")
		9:
			if t < 0.3:
				return false
			if c.mode == "climb" or c.mode == "thrown":
				if c.mode == "climb":
					_play_climb()
				if not _until(c.mode != "climb" and c.mode != "thrown", delta, 120.0, "leo hết hang (bậc %d)" % c.level):
					t = 1.0
					return false
		10:
			_touch(0, Vector2.ZERO, false)
			if not _until(c.mode == "field", delta, 5.0, "ra khỏi hang, tự sang cánh đồng"):
				return false
		11:
			if t < 0.3:
				return false
			_ok(c.level == 12 and not c.first_win and v.home.xp == xp0 + 40, "lần sau không thưởng thêm (%d)" % v.home.xp)
			_tap("pause", main._chits)
		12:
			if t < 0.3:
				return false
			_tap("leave", main._chits)
		13:
			if t < 0.6:
				return false
			_ok(main.screen == main.Scr.VILLAGE and v.room == "field", "về lại Cánh đồng")
			print("Cảm ứng đuổi bắt: ", "OK" if fails == 0 else "%d SAI" % fails)
			quit(1 if fails > 0 else 0)
			return false
	step += 1
	t = 0.0
	_waited = 0.0
	return false
