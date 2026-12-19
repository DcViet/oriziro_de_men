extends SceneTree
## Thử điều khiển cảm ứng ở Làng Dế bằng sự kiện chạm giả: giữ mũi tên, trượt sang mũi tên khác,
## trượt ra ngoài thì thả, chạm nút bàn tay và dòng gợi ý để hái cỏ, hai ngón cùng lúc.
##   godot --path godot --resolution 1280x720 -s tests/touch_village.gd

var main: Node
var step := 0
var t := 0.0
var fails := 0
var f: Array


func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	main.skip_title = true
	root.add_child(main)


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
				v.enter("meadow")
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
				_ok(main.screen == main.Scr.VILLAGE and v.room == "meadow" and absf(v.x - v.spot_x("pasture")) < 200.0 and absf(v.x - v.spot_x("pasture")) > 120.0, "ra góc dưới trái thì về Đồi cỏ, cạnh cửa Bãi Cỏ Sương (màn %s, phòng %s, x %.0f)" % [str(main.screen), v.room, v.x])
				print("Cảm ứng: ", "OK" if fails == 0 else "%d sai" % fails)
				quit(1 if fails > 0 else 0)
	return false
