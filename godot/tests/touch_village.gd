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
				# Hái cỏ, hứng sương ở Đồi cỏ (ngoài hang).
				v.enter("meadow")
				v.x = v.spot_x("grass")
				_touch(3, _at("hand"), true)
				_touch(3, Vector2.ZERO, false)
				step = 6
				t = 0.0
		6:
			if t > 0.2:
				_ok(v.home.busy == "grass", "chạm nút bàn tay ở bụi cỏ thì hái (busy=%s)" % v.home.busy)
				step = 7
				t = 0.0
		7:
			if t > 1.2:
				_ok(v.home.grass == 2, "hái xong được 2 cỏ (cỏ %d, busy %s, x %.0f)" % [v.home.grass, v.home.busy, v.x])
				v.x = v.spot_x("dew")
				step = 8
				t = 0.0
		8:
			if t > 0.2:
				_touch(4, _at("hand"), true)
				_touch(4, Vector2.ZERO, false)
				step = 9
				t = 0.0
		9:
			if t > 0.2:
				_ok(v.home.busy == "dew", "chạm nút bàn tay ở lá sương thì hứng sương")
				print("Cảm ứng: ", "OK" if fails == 0 else "%d sai" % fails)
				quit(1 if fails > 0 else 0)
	return false
