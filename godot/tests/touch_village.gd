extends SceneTree
## Thử điều khiển cảm ứng ở Làng Dế bằng sự kiện chạm giả: giữ mũi tên, trượt sang mũi tên khác,
## trượt ra ngoài thì thả, chạm nút bàn tay và dòng gợi ý để hái cỏ, hai ngón cùng lúc.
##   godot --path godot --resolution 1280x720 -s tests/touch_village.gd

var main: Node
var step := 0
var t := 0.0
var fails := 0
var f: Array
var _sound0 := true
var _pan0 := Vector2.ZERO
var _zoom0 := 1.0


## Tâm khung xem bản đồ hang phóng to, đổi sang tọa độ màn hình.
func _c() -> Vector2:
	return JournalView.MAP_VIEW.get_center() * float(f[0]) + (f[1] as Vector2)


func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	main.skip_title = true
	root.add_child(main)
	# Mọi lối đã mở (đã thắng cả bốn đối thủ) để bài thử cảm ứng đi khắp làng; khóa đường đã có kiểm thử riêng ở test_sim.
	main.save.duel_won.assign([true, true, true, true])


func _ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("SAI: ", what)


## Tâm nút theo id, đổi sang tọa độ màn hình.
func _at(id: String) -> Vector2:
	for h in main._vhits:
		if String(h["id"]) == id:
			var c: Vector2 = (h["rect"] as Rect2).get_center()
			return c * float(f[0]) + (f[1] as Vector2)
	return Vector2(-1000, -1000)


func _touch(i: int, p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = p
	e.pressed = down
	main._input(e)


func _drag(i: int, p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = p
	main._input(e)


func _process(delta: float) -> bool:
	t += delta
	var v: VillageSim = main.village
	f = VillageView.fit(Vector2(main.W, main.H))
	match step:
		0:
			if t > 0.5:
				v.home.grass = 0
				v.home.dew = 0
				v.x = 300.0
				_touch(0, _at("right"), true)
				step = 1
				t = 0.0
		1:
			if t > 0.4:
				_ok(main._vheld["right"] and v.x > 330.0, "giữ mũi tên phải thì đi sang phải (x=%.0f)" % v.x)
				_drag(0, _at("left"))
				step = 2
				t = 0.0
		2:
			if t > 0.1:
				_ok(main._vheld["left"] and not main._vheld["right"], "trượt sang mũi tên trái thì đổi hướng")
				_drag(0, Vector2(640, 300) * float(f[0]) + (f[1] as Vector2))
				step = 3
				t = 0.0
		3:
			if t > 0.1:
				_ok(not main._vheld["left"], "trượt ra ngoài thì thả")
				_touch(0, Vector2.ZERO, false)
				# Hai ngón: một giữ phải, một chạm nút nhảy.
				_touch(1, _at("right"), true)
				_touch(2, _at("up"), true)
				_touch(2, _at("up"), false)
				step = 4
				t = 0.0
		4:
			if t > 0.15:
				_ok(main._vheld["right"], "ngón thứ nhất vẫn giữ mũi tên khi ngón thứ hai nhảy")
				_ok(v.action == "jump", "ngón thứ hai chạm nút nhảy (hành động: %s)" % v.action)
				_touch(1, Vector2.ZERO, false)
				step = 5
				t = 0.8
		5:
			if t > 1.6:
				v.action = ""
				# Bãi Cỏ Sương là điểm đến riêng: đứng ở cửa, chạm nút bàn tay thì chuyển cảnh sang bãi.
				v.enter("tunnel2")
				v.x = v.spot_x("pasture")
				step = 6
				t = 0.0
		6:
			if t > 0.2 and main._fade_phase == 0 and main.screen == main.Scr.VILLAGE and not main._vhits.is_empty():
				_touch(3, _at("hand"), true)
				_touch(3, Vector2.ZERO, false)
				t = 0.0
				step = 61
		61:
			if t > 0.08 and t < 0.16:
				_ok(main._fade_phase == 1 and main.screen == main.Scr.VILLAGE, "bấm cửa thì màn tối dần, chưa đổi ngay")
			if t > 0.7:
				_ok(main.screen == main.Scr.PASTURE and main._fade_phase == 0, "chuyển cảnh xong thì ở Bãi Cỏ Sương (màn %s)" % str(main.screen))
				_ok(main.pasture.pos == PastureSim.START, "vào bãi là cầm lái ngay")
				# Cần điều khiển như các map 2.5D: đẩy cần lên phải thì Mèn đi dọc đường mòn.
				var stick := DuelView.STICK * float(f[0]) + (f[1] as Vector2)
				_touch(4, stick + Vector2(40, -25) * float(f[0]), true)
				step = 7
				t = 0.0
		7:
			if t > 0.8:
				var pa: PastureSim = main.pasture
				_ok(pa.pos.distance_to(PastureSim.START) > 20.0 and pa.walking, "đẩy cần thì Mèn đi (x %.0f)" % pa.pos.x)
				_touch(4, Vector2.ZERO, false)
				# Quay lại, đi ra góc dưới trái thì về Đồi cỏ.
				pa.pos = Vector2(60.0, 672.0)
				var stick2 := DuelView.STICK * float(f[0]) + (f[1] as Vector2)
				_touch(5, stick2 + Vector2(-45, 20) * float(f[0]), true)
				step = 8
				t = 0.0
		8:
			if t > 1.2:
				_touch(5, Vector2.ZERO, false)
				_ok(main.screen == main.Scr.VILLAGE and v.room == "tunnel2" and absf(v.x - v.spot_x("pasture")) < 200.0 and absf(v.x - v.spot_x("pasture")) > 120.0, "ra góc dưới trái thì về hang trống, cạnh lối lên Bãi Cỏ Sương (màn %s, phòng %s, x %.0f)" % [str(main.screen), v.room, v.x])
				# Sổ Nhật ký: nút Nhật ký mở sổ, chạm tab đổi trang, chọn phòng trên bản đồ, chạm ngoài sổ thì gập.
				v.enter("meadow")
				step = 9
				t = 0.0
		9:
			if t > 0.3 and not main._vhits.is_empty() and _at("book").x > 0.0:
				_ok(_at("bag").x < 0.0, "chưa mở sổ thì chưa có tab")
				_touch(6, _at("book"), true)
				_touch(6, Vector2.ZERO, false)
				step = 10
				t = 0.0
		10:
			if v.book_ready():
				_ok(v.mode == "journal", "bấm Nhật ký thì mở sổ ở trang Nhật ký (%s)" % v.mode)
				_touch(7, _at("jr-ch0"), true)
				_touch(7, Vector2.ZERO, false)
				_touch(7, _at("bag"), true)
				_touch(7, Vector2.ZERO, false)
				step = 11
				t = 0.0
			elif t > 2.0:
				_ok(false, "sổ mở xong trong 2 giây")
				step = 16
		11:
			if t > 0.1:
				_ok(v.mode == "bag", "chạm tab Túi đồ (%s)" % v.mode)
				_touch(7, _at("jr-gear"), true)
				_touch(7, Vector2.ZERO, false)
				step = 12
				t = 0.0
		12:
			if t > 0.1:
				_ok(v.jr.gear, "chạm nút Trang bị thì xem tủ trang phục")
				_ok(v.jr.is_worn("hat"), "Mèn đang đội nón")
				_touch(7, _at("jr-slhead"), true)
				_touch(7, Vector2.ZERO, false)
				step = 13
				t = 0.0
		13:
			if t > 0.1:
				_ok(v.jr.is_worn("hat"), "trang bị đang khóa: chạm ô Đầu không tháo nón")
				_touch(7, _at("jr-bihat"), true)
				_touch(7, Vector2.ZERO, false)
				step = 40
				t = 0.0
		40:
			if t > 0.1:
				_ok(v.jr.is_worn("hat"), "trang bị đang khóa: nón vẫn đội")
				_touch(7, _at("quest"), true)
				_touch(7, Vector2.ZERO, false)
				step = 14
				t = 0.0
		14:
			if t > 0.1:
				_ok(v.mode == "quest", "sang tab Nhiệm vụ (%s)" % v.mode)
				_touch(7, _at("jr-qs2"), true)
				_touch(7, Vector2.ZERO, false)
				_touch(7, _at("map"), true)
				_touch(7, Vector2.ZERO, false)
				step = 22
				t = 0.0
		22:
			if t > 0.1:
				_touch(7, _at("jr-mp2"), true)
				_touch(7, Vector2.ZERO, false)
				step = 23
				t = 0.0
		23:
			if t > 0.1:
				_touch(7, _at("jr-go2"), true)
				_touch(7, Vector2.ZERO, false)
				step = 15
				t = 0.0
		15:
			if t > 0.2:
				_ok(v.jr.mission == 2 and v.room == "field" and v.mode == "", "chọn Chợ Lá trên bản đồ rồi bấm đến thì tới Cánh đồng (phòng %s)" % v.room)
				_touch(8, _at("book"), true)
				_touch(8, Vector2.ZERO, false)
				step = 17
				t = 0.0
		17:
			if v.book_ready():
				_ok(v.mode == "map", "mở lại sổ ở tab vừa xem (%s)" % v.mode)
				_touch(9, _at("close"), true)
				_touch(9, Vector2.ZERO, false)
				step = 18
				t = 0.0
			elif t > 2.0:
				_ok(false, "sổ mở lại được")
				step = 16
		18:
			if t > 0.1:
				_ok(v.mode == "", "chạm nút đóng thì gập sổ")
				_touch(9, _at("pause"), true)
				_touch(9, Vector2.ZERO, false)
				step = 19
				t = 0.0
		19:
			if t > 0.1:
				_ok(v.mode == "pause", "bấm Tạm dừng thì hiện bảng Tạm dừng (%s)" % v.mode)
				_sound0 = main.save.sound
				_touch(9, _at("sound"), true)
				_touch(9, Vector2.ZERO, false)
				step = 20
				t = 0.0
		20:
			if t > 0.1:
				_ok(main.save.sound != _sound0, "nút âm thanh trong bảng Tạm dừng bật tắt được")
				_touch(9, _at("sound"), true)
				_touch(9, Vector2.ZERO, false)
				_touch(9, _at("check"), true)
				_touch(9, Vector2.ZERO, false)
				step = 21
				t = 0.0
		21:
			if t > 0.1:
				_ok(main.save.sound == _sound0 and v.mode == "", "bật lại âm thanh rồi Tiếp tục thì đóng bảng (%s)" % v.mode)
				# Các gói đang khóa: màn làng không có nút Cửa hàng.
				var has_shop := false
				for h in main._vhits:
					has_shop = has_shop or String(h["id"]) == "shop"
				_ok(not has_shop, "gói khóa thì không có nút Cửa hàng")
				step = 28
				t = 0.0
		24:
			if v.book_ready():
				_ok(v.mode == "shop", "bấm Cửa hàng thì mở cửa hàng (%s)" % v.mode)
				_touch(9, _at("jr-sp2"), true)
				_touch(9, Vector2.ZERO, false)
				step = 25
				t = 0.0
			elif t > 2.0:
				_ok(false, "cửa hàng mở xong trong 2 giây")
				step = 16
		25:
			if t > 0.1:
				_ok(v.jr.shop == 2, "chọn gói trang trí")
				_touch(9, _at("jr-buy"), true)
				_touch(9, Vector2.ZERO, false)
				step = 26
				t = 0.0
		26:
			if t > 0.1:
				_ok(not v.jr.shop_ask and main.save.purchased.is_empty() and v.jr.shop_note == "jr_buy_disabled", "gói Noel tạm khóa: bấm Mua không hỏi, không mua")
				step = 29
				t = 0.0
		27:
			if t > 0.1:
				_ok(main.save.purchased.has("noel_decor") and v.jr.shop_done == "noel_decor", "xác nhận thì mua xong (chế độ thử)")
				_touch(9, _at("jr-sd"), true)
				_touch(9, Vector2.ZERO, false)
				step = 29
				t = 0.0
		29:
			if t > 0.1:
				_touch(9, _at("close"), true)
				_touch(9, Vector2.ZERO, false)
				step = 28
				t = 0.0
		28:
			if t > 0.1:
				_ok(v.mode == "" and v.jr.shop_done == "", "đóng bảng mua rồi đóng cửa hàng (%s)" % v.mode)
				v.press("map")
				step = 30
				t = 0.0
		30:
			if v.book_ready():
				# Chạm góc trên trái của bản đồ nhỏ (tránh trúng một chấm phòng).
				for h in main._vhits:
					if String(h["id"]) == "jr-zoom":
						_touch(9, ((h["rect"] as Rect2).position + Vector2(6, 6)) * float(f[0]) + (f[1] as Vector2), true)
						_touch(9, Vector2.ZERO, false)
				step = 31
				t = 0.0
			elif t > 2.0:
				_ok(false, "sổ mở ở tab Bản đồ")
				step = 16
		31:
			if v.book_ready():
				_ok(v.mode == "cavemap", "chạm bản đồ nhỏ thì mở bản đồ hang phóng to (%s)" % v.mode)
				_ok(v.jr.map_zoom == 1.0, "mở ra mặc định 1× (vừa khung)")
				for n in 2:
					_touch(9, _at("mz+"), true)
					_touch(9, Vector2.ZERO, false)
				step = 38
				t = 0.0
		38:
			if t > 0.1:
				_ok(absf(v.jr.map_zoom - 2.25) < 0.01, "nút + hai lần thì ×2,25 (%.2f)" % v.jr.map_zoom)
				_pan0 = v.jr.map_pan
				_zoom0 = v.jr.map_zoom
				_touch(9, _c(), true)
				step = 32
				t = 0.0
			elif t > 2.0:
				_ok(false, "bản đồ phóng to mở xong")
				step = 16
		32:
			if t > 0.1:
				_drag(9, _c() + Vector2(60, 0) * float(f[0]))
				_drag(9, _c() + Vector2(200, 0) * float(f[0]))
				_touch(9, Vector2.ZERO, false)
				step = 33
				t = 0.0
		33:
			if t > 0.1:
				_ok(v.mode == "cavemap" and v.jr.map_pan.x < _pan0.x - 100.0, "kéo sang phải thì bản đồ đi theo ngón (không bị coi là chạm chấm), tâm %s" % str(v.jr.map_pan))
				_touch(9, _c() - Vector2(100, 0) * float(f[0]), true)
				_touch(10, _c() + Vector2(100, 0) * float(f[0]), true)
				step = 34
				t = 0.0
		34:
			if t > 0.1:
				_drag(9, _c() - Vector2(160, 0) * float(f[0]))
				_drag(10, _c() + Vector2(160, 0) * float(f[0]))
				_touch(9, Vector2.ZERO, false)
				_touch(10, Vector2.ZERO, false)
				step = 35
				t = 0.0
		35:
			if t > 0.1:
				_ok(v.jr.map_zoom > _zoom0 + 0.3, "hai ngón giãn ra thì phóng to (%.2f -> %.2f)" % [_zoom0, v.jr.map_zoom])
				_zoom0 = v.jr.map_zoom
				_touch(9, _at("mz-"), true)
				_touch(9, Vector2.ZERO, false)
				step = 36
				t = 0.0
		36:
			if t > 0.1:
				_ok(v.jr.map_zoom < _zoom0, "nút − thu nhỏ")
				_touch(9, _at("close"), true)
				_touch(9, Vector2.ZERO, false)
				step = 37
				t = 0.0
		37:
			if t > 0.1:
				_ok(v.mode == "map", "đóng bản đồ phóng to thì về tab Bản đồ (%s)" % v.mode)
				step = 16
		16:
			print("Cảm ứng: ", "OK" if fails == 0 else "%d sai" % fails)
			quit(1 if fails > 0 else 0)
	return false
