class_name MapArt
## Bản đồ du ký dạng cắt ngang: mặt đất có đồi cỏ và cây lớn, bên dưới là mạng
## đường hầm nối các căn phòng ấm đèn. Bố cục lấy cảm hứng từ tranh minh họa
## cắt ngang hang thú; hình vẽ là bản tự dựng bằng code, không dùng ảnh gốc.
##
## Tọa độ thế giới 1600 x 900. Mỗi chương là một điểm trên bản đồ; Dế Mèn đi
## dọc theo đường hầm (route) từ điểm này sang điểm kia.

const W := 1600.0
const H := 900.0
## Chừa lề ngoài khung thế giới để màn hình rộng hơn vẫn kín nền.
const MARGIN := 900.0
const TOKEN_R := 30.0
const HIT_R := 64.0

const SOIL_TOP := Color("84511f")
const SOIL_BOTTOM := Color("2b1509")
const TUNNEL_EDGE := Color("7a4a22")
const TUNNEL_FILL := Color("dba867")
const TUNNEL_HI := Color("f0cc92")

## Đường hầm đi được: khóa "a-b" → các điểm điều khiển của đường cong.
const EDGES := {
	"home-a": [Vector2(250, 345), Vector2(325, 398), Vector2(420, 432)],
	"a-ch1": [Vector2(420, 432), Vector2(414, 350), Vector2(420, 276)],
	"a-b": [Vector2(420, 432), Vector2(560, 452), Vector2(700, 432)],
	"b-ch2": [Vector2(700, 432), Vector2(692, 505), Vector2(700, 585)],
	"b-c": [Vector2(700, 432), Vector2(850, 416), Vector2(1000, 432)],
	"c-ch3": [Vector2(1000, 432), Vector2(1006, 345), Vector2(1000, 262)],
	"c-d": [Vector2(1000, 432), Vector2(1120, 447), Vector2(1230, 432)],
	"d-ch5": [Vector2(1230, 432), Vector2(1242, 570), Vector2(1230, 720)],
	"d-e": [Vector2(1230, 432), Vector2(1320, 416), Vector2(1400, 432)],
	"e-ch4": [Vector2(1400, 432), Vector2(1394, 340), Vector2(1400, 252)],
}

## Đường hầm trang trí (không đi được): các phòng phụ nối vào đường chính.
const DECOR_TUNNELS: Array = [
	[Vector2(560, 392), Vector2(560, 452)],
	[Vector2(860, 385), Vector2(850, 416)],
	[Vector2(1110, 520), Vector2(1120, 447)],
	[Vector2(480, 585), Vector2(510, 520), Vector2(560, 452)],
	[Vector2(985, 655), Vector2(1030, 600), Vector2(1110, 560)],
	[Vector2(1455, 558), Vector2(1478, 495), Vector2(1500, 445)],
	[Vector2(262, 548), Vector2(262, 470), Vector2(325, 398)],
	[Vector2(605, 588), Vector2(570, 612), Vector2(568, 640)],
	[Vector2(1060, 706), Vector2(1100, 716), Vector2(1135, 722)],
	[Vector2(1400, 432), Vector2(1500, 445), Vector2(1700, 440)],
]

## Phòng: pos, rx, ry, kind. Phòng của chương có thêm "node".
const ROOMS: Array = [
	{"pos": Vector2(250, 345), "rx": 112.0, "ry": 66.0, "kind": "home", "seed": 1},
	{"pos": Vector2(560, 340), "rx": 72.0, "ry": 50.0, "kind": "library", "seed": 2},
	{"pos": Vector2(860, 328), "rx": 88.0, "ry": 56.0, "kind": "dining", "seed": 3},
	{"pos": Vector2(1110, 570), "rx": 74.0, "ry": 52.0, "kind": "pantry", "seed": 4},
	{"pos": Vector2(480, 650), "rx": 92.0, "ry": 60.0, "kind": "garden", "seed": 5},
	{"pos": Vector2(985, 710), "rx": 78.0, "ry": 52.0, "kind": "bedroom", "seed": 6},
	{"pos": Vector2(1455, 610), "rx": 84.0, "ry": 58.0, "kind": "library", "seed": 7},
	{"pos": Vector2(262, 605), "rx": 88.0, "ry": 56.0, "kind": "pantry", "seed": 8},
	{"pos": Vector2(700, 590), "rx": 98.0, "ry": 62.0, "kind": "roots", "seed": 9, "node": 1},
	{"pos": Vector2(1230, 725), "rx": 104.0, "ry": 64.0, "kind": "deep", "seed": 10, "node": 4},
]


static func surface_y(x: float) -> float:
	return 272.0 + 10.0 * sin(x * 0.006 + 0.8) + 6.0 * sin(x * 0.017)


## Vị trí điểm trên bản đồ theo mã: "home", "a".."e", "ch1".."ch5".
static func point(id: String) -> Vector2:
	match id:
		"ch1":
			return Vector2(420.0, surface_y(420.0) + 4.0)
		"ch3":
			return Vector2(1000.0, surface_y(1000.0) + 4.0)
		"ch4":
			return Vector2(1400.0, surface_y(1400.0) + 4.0)
		"ch2":
			return Vector2(700.0, 585.0)
		"ch5":
			return Vector2(1230.0, 725.0)
		"home":
			return Vector2(250.0, 345.0)
		"a":
			return Vector2(420.0, 432.0)
		"b":
			return Vector2(700.0, 432.0)
		"c":
			return Vector2(1000.0, 432.0)
		"d":
			return Vector2(1230.0, 432.0)
		_:
			return Vector2(1400.0, 432.0)


static func chapter_id(i: int) -> String:
	return "ch%d" % (i + 1)


## Chỗ đặt nút số của chương: bảng gỗ nổi phía trên cửa hang (mặt đất) hoặc giữa phòng.
static func token_pos(i: int) -> Vector2:
	var p := point(chapter_id(i))
	if p.y < 300.0:
		return p + Vector2(0.0, -78.0)
	return p + Vector2(0.0, -6.0)


## Chuỗi điểm Dế Mèn đi từ `from_id` đến `to_id` dọc đường hầm.
static func route(from_id: String, to_id: String) -> PackedVector2Array:
	if from_id == to_id:
		return PackedVector2Array([point(from_id)])
	# Tìm đường đi bằng BFS trên đồ thị các điểm.
	var adj := {}
	for key in EDGES:
		var ab: PackedStringArray = String(key).split("-")
		adj[ab[0]] = adj.get(ab[0], []) + [ab[1]]
		adj[ab[1]] = adj.get(ab[1], []) + [ab[0]]
	var prev := {from_id: ""}
	var queue: Array = [from_id]
	while not queue.is_empty():
		var cur: String = queue.pop_front()
		if cur == to_id:
			break
		for nb in adj.get(cur, []):
			if not prev.has(nb):
				prev[nb] = cur
				queue.append(nb)
	if not prev.has(to_id):
		return PackedVector2Array([point(from_id)])
	var ids: Array = []
	var at: String = to_id
	while at != "":
		ids.push_front(at)
		at = prev[at]
	var out := PackedVector2Array()
	for i in ids.size() - 1:
		var a: String = ids[i]
		var b: String = ids[i + 1]
		var ctrl: Array
		var rev := false
		if EDGES.has(a + "-" + b):
			ctrl = EDGES[a + "-" + b]
		else:
			ctrl = EDGES[b + "-" + a]
			rev = true
		var pts := PackedVector2Array(ctrl)
		if rev:
			pts.reverse()
		var sampled := Art.curve(pts, 10)
		if not out.is_empty():
			sampled.remove_at(0)
		out.append_array(sampled)
	return out


static func path_length(pts: PackedVector2Array) -> float:
	var total := 0.0
	for i in pts.size() - 1:
		total += pts[i].distance_to(pts[i + 1])
	return total


## Điểm cách đầu đường `dist` pixel, kèm hướng đi (trả về [vị trí, hướng]).
static func point_along(pts: PackedVector2Array, dist: float) -> Array:
	var left := dist
	for i in pts.size() - 1:
		var seg := pts[i].distance_to(pts[i + 1])
		if left <= seg or i == pts.size() - 2:
			var k := clampf(left / maxf(seg, 0.001), 0.0, 1.0)
			return [pts[i].lerp(pts[i + 1], k), pts[i + 1] - pts[i]]
		left -= seg
	return [pts[pts.size() - 1], Vector2.RIGHT]


# ------------------------------------------------------------------ lớp tĩnh

static func draw_static(ci: CanvasItem) -> void:
	var x0 := -MARGIN
	var x1 := W + MARGIN
	_sky(ci, x0, x1)
	_hills(ci, x0, x1)
	_back_trees(ci)
	_soil(ci, x0, x1)
	_soil_texture(ci)
	_big_trees(ci)
	_stump(ci)
	for t in DECOR_TUNNELS:
		_tunnel(ci, PackedVector2Array(t), 34.0)
	for key in EDGES:
		var w := 38.0 if String(key).contains("ch") else 46.0
		_tunnel(ci, PackedVector2Array(EDGES[key]), w)
	_ladders(ci)
	for r in ROOMS:
		_room(ci, r)
	_entrances(ci)
	_surface_grass(ci, x0, x1)
	_hanging_roots(ci)


static func _sky(ci: CanvasItem, x0: float, x1: float) -> void:
	Art.vgrad(ci, Rect2(x0, -700.0, x1 - x0, 700.0), Color("a9dcee"), Color("a9dcee"))
	Art.vgrad(ci, Rect2(x0, 0.0, x1 - x0, 330.0), Color("a9dcee"), Color("f4f2d6"))
	for i in 7:
		var cx := x0 + 400.0 + i * 420.0 + Art.hash01(i, 1) * 120.0
		var cy := 40.0 + 70.0 * Art.hash01(i, 2)
		for k in 4:
			Art.ellipse(ci, Vector2(cx + k * 46.0, cy + (k % 2) * 10.0), 62.0 - k * 7.0, 22.0, Color(1, 1, 1, 0.7), 0.0, 18)


static func _hill_poly(x0: float, x1: float, base: float, amp: float, freq: float, ph: float, bottom: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var x := x0
	while x <= x1:
		var u := x * freq + ph
		pts.append(Vector2(x, base - amp * (0.5 + 0.32 * sin(u) + 0.18 * sin(u * 2.3 + 1.1))))
		x += 24.0
	pts.append(Vector2(x1, bottom))
	pts.append(Vector2(x0, bottom))
	return pts


static func _hills(ci: CanvasItem, x0: float, x1: float) -> void:
	var layers := [
		[200.0, 120.0, 0.0034, 0.5, Color("bddca0"), Color("cfe8b4")],
		[238.0, 100.0, 0.0045, 2.2, Color("a4d08a"), Color("bde2a2")],
		[268.0, 80.0, 0.0058, 4.0, Color("8cc372"), Color("a3d489")],
	]
	for L in layers:
		var base: float = L[0]
		var pts := _hill_poly(x0, x1, base, L[1], L[2], L[3], 330.0)
		ci.draw_colored_polygon(pts, L[4])
		# Vân chéo mảnh trên sườn đồi.
		var x := x0
		var idx := 0
		while x < x1:
			var u := x * float(L[2]) + float(L[3])
			var top := base - float(L[1]) * (0.5 + 0.32 * sin(u) + 0.18 * sin(u * 2.3 + 1.1))
			var ly := top + 8.0 + (base + 40.0 - top) * Art.hash01(idx, int(base))
			ci.draw_line(Vector2(x, ly), Vector2(x - 12.0, ly + 22.0), L[5], 2.0, true)
			x += 15.0
			idx += 1


static func _back_trees(ci: CanvasItem) -> void:
	# Cây tròn nhỏ trên đồi xa, vài mái nhà và hàng rào.
	for i in 16:
		var x := 40.0 + i * 108.0 + Art.hash01(i, 3) * 50.0
		if x > 120.0 and x < 520.0:
			continue
		var by := 196.0 + 46.0 * Art.hash01(i, 4)
		var s := 0.7 + 0.7 * Art.hash01(i, 5)
		ci.draw_rect(Rect2(x - 2.5 * s, by - 6.0 * s, 5.0 * s, 20.0 * s), Color("5d4a2c"))
		var g := Color("5e9a4e").lerp(Color("8fb860"), Art.hash01(i, 6))
		Art.blob(ci, Vector2(x, by - 20.0 * s), 18.0 * s, 20.0 * s, g.darkened(0.2), i + 20, 0.08, 20)
		Art.blob(ci, Vector2(x - 3.0 * s, by - 23.0 * s), 15.0 * s, 17.0 * s, g, i + 40, 0.08, 20)
	for hx: float in [760.0, 1175.0]:
		var hy: float = 192.0 + (hx - 760.0) * 0.02
		ci.draw_rect(Rect2(hx - 14.0, hy - 16.0, 28.0, 18.0), Color("f1e4c4"))
		ci.draw_colored_polygon(PackedVector2Array([Vector2(hx - 19.0, hy - 15.0), Vector2(hx, hy - 31.0), Vector2(hx + 19.0, hy - 15.0)]), Color("c4673a"))
		ci.draw_rect(Rect2(hx - 4.0, hy - 10.0, 8.0, 12.0), Color("7a4a22"))
	for fx in [560.0, 1020.0]:
		var fy := 246.0
		for p in 7:
			ci.draw_line(Vector2(fx + p * 22.0, fy - 12.0 - p * 1.5), Vector2(fx + p * 22.0, fy + 8.0 - p * 1.5), Color("6b4a26"), 3.0, true)
		ci.draw_line(Vector2(fx, fy - 6.0), Vector2(fx + 132.0, fy - 15.0), Color("6b4a26"), 2.5, true)
		ci.draw_line(Vector2(fx, fy + 1.0), Vector2(fx + 132.0, fy - 8.0), Color("6b4a26"), 2.5, true)


static func _soil(ci: CanvasItem, x0: float, x1: float) -> void:
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	var x := x0
	while x <= x1:
		pts.append(Vector2(x, surface_y(x)))
		cols.append(SOIL_TOP)
		x += 24.0
	pts.append(Vector2(x1, 1700.0))
	cols.append(SOIL_BOTTOM)
	pts.append(Vector2(x0, 1700.0))
	cols.append(SOIL_BOTTOM)
	# Đa giác nhiều đỉnh: chia thành các dải để màu chuyển theo chiều sâu.
	var n := pts.size() - 2
	for i in n - 1:
		var q := PackedVector2Array([pts[i], pts[i + 1], Vector2(pts[i + 1].x, 1700.0), Vector2(pts[i].x, 1700.0)])
		var qc := PackedColorArray([SOIL_TOP, SOIL_TOP, SOIL_BOTTOM, SOIL_BOTTOM])
		ci.draw_polygon(q, qc)


static func _soil_texture(ci: CanvasItem) -> void:
	# Mảng đất sẫm làm lớp đất có chiều sâu.
	for i in 26:
		var c := Vector2(-600.0 + Art.hash01(i, 1) * (W + 1200.0), 330.0 + Art.hash01(i, 2) * 700.0)
		Art.blob(ci, c, 90.0 + 160.0 * Art.hash01(i, 3), 40.0 + 70.0 * Art.hash01(i, 4), Color(0.12, 0.06, 0.02, 0.22), i, 0.2, 20)
	# Đá cuội và sỏi.
	for i in 90:
		var c := Vector2(-500.0 + Art.hash01(i, 5) * (W + 1000.0), 320.0 + Art.hash01(i, 6) * 900.0)
		var s := 5.0 + 11.0 * Art.hash01(i, 7)
		Art.ellipse(ci, c, s * 1.3, s, Color(0.62, 0.58, 0.54, 0.5), Art.hash01(i, 8) * 3.0, 10)
		Art.ellipse(ci, c + Vector2(-s * 0.25, -s * 0.25), s * 0.7, s * 0.5, Color(0.85, 0.8, 0.74, 0.35), 0.0, 8)
	# Rễ nền sẫm chạy chéo trong đất.
	for i in 14:
		var sx := -400.0 + Art.hash01(i, 9) * (W + 800.0)
		var sy := 300.0 + Art.hash01(i, 10) * 500.0
		var dir := 1.0 if Art.hash01(i, 11) > 0.5 else -1.0
		var pts := PackedVector2Array()
		for k in 5:
			pts.append(Vector2(sx + dir * k * 90.0, sy + sin(k * 1.3 + i) * 40.0 + k * 20.0))
		Art.taper(ci, pts, 10.0 + 8.0 * Art.hash01(i, 12), 2.0, Color(0.2, 0.1, 0.04, 0.7))


static func _tunnel(ci: CanvasItem, pts: PackedVector2Array, width: float) -> void:
	Art.tube(ci, pts, width + 12.0, TUNNEL_EDGE)
	Art.tube(ci, pts, width, TUNNEL_FILL)
	var up := PackedVector2Array()
	for p in pts:
		up.append(p + Vector2(0.0, -width * 0.22))
	Art.tube(ci, up, width * 0.28, TUNNEL_HI)


static func _ladders(ci: CanvasItem) -> void:
	var spots := [Vector2(414, 330), Vector2(1006, 330), Vector2(1394, 330), Vector2(1240, 580), Vector2(692, 505)]
	for p in spots:
		var top: Vector2 = p + Vector2(0.0, -46.0)
		var bot: Vector2 = p + Vector2(0.0, 46.0)
		ci.draw_line(top + Vector2(-9.0, 0.0), bot + Vector2(-9.0, 0.0), Color("7a4a22"), 3.0, true)
		ci.draw_line(top + Vector2(9.0, 0.0), bot + Vector2(9.0, 0.0), Color("7a4a22"), 3.0, true)
		for k in 8:
			var y := top.y + 6.0 + k * 12.0
			ci.draw_line(Vector2(p.x - 9.0, y), Vector2(p.x + 9.0, y), Color("7a4a22"), 2.5, true)


# ------------------------------------------------------------------ cây và mặt đất

static func _trunk(ci: CanvasItem, pts: PackedVector2Array, light: Color, dark: Color) -> void:
	ci.draw_colored_polygon(pts, dark)
	# Mặt sáng lệch về bên trái.
	var inner := PackedVector2Array()
	for p in pts:
		inner.append(p.lerp(Vector2(pts[0].x + (pts[1].x - pts[0].x) * 0.5, p.y), 0.18))
	ci.draw_colored_polygon(inner, light)


static func _big_trees(ci: CanvasItem) -> void:
	var sy := surface_y(150.0)
	_trunk(ci, PackedVector2Array([Vector2(30, -40), Vector2(200, -40), Vector2(228, 160), Vector2(280, sy + 4), Vector2(10, sy + 14), Vector2(70, 150)]), Color("dccaa0"), Color("bba67c"))
	_trunk(ci, PackedVector2Array([Vector2(250, -40), Vector2(410, -40), Vector2(430, 140), Vector2(490, surface_y(420.0)), Vector2(330, surface_y(330.0) + 2.0), Vector2(310, 130)]), Color("e2d2aa"), Color("c3ae84"))
	for i in 9:
		var x := 60.0 + i * 38.0
		ci.draw_line(Vector2(x, 20.0), Vector2(x + 12.0, 200.0), Color(0.45, 0.36, 0.22, 0.35), 2.0, true)
	# Rễ cây lớn trải xuống đất, vòng quanh phòng nhà Dế Mèn.
	var roots := [
		[Vector2(70, 268), Vector2(60, 330), Vector2(110, 410), Vector2(60, 480)],
		[Vector2(120, 270), Vector2(150, 360), Vector2(190, 440), Vector2(150, 520)],
		[Vector2(230, 272), Vector2(300, 330), Vector2(350, 390), Vector2(400, 470)],
		[Vector2(280, 270), Vector2(370, 320), Vector2(470, 345), Vector2(520, 410)],
		[Vector2(20, 280), Vector2(-20, 340), Vector2(10, 420), Vector2(-40, 500)],
		[Vector2(340, 280), Vector2(420, 300), Vector2(480, 290), Vector2(560, 330)],
		[Vector2(170, 280), Vector2(200, 330), Vector2(310, 345), Vector2(350, 420)],
	]
	for r in roots:
		Art.taper(ci, PackedVector2Array(r), 16.0, 2.5, Color("d6b07a"))
		var hi := PackedVector2Array()
		for p in r:
			hi.append(p + Vector2(-3.0, -2.0))
		Art.taper(ci, hi, 5.0, 1.0, Color("efd6a6"))
	# Cây xanh xám bên phải, rễ tỏa rộng.
	var rx := 1480.0
	var ry := surface_y(rx)
	_trunk(ci, PackedVector2Array([Vector2(rx - 18, ry - 150), Vector2(rx + 18, ry - 150), Vector2(rx + 26, ry), Vector2(rx - 26, ry)]), Color("8a6a46"), Color("6b4f30"))
	for i in 9:
		var a := Vector2(rx + (Art.hash01(i, 21) - 0.5) * 150.0, ry - 190.0 - Art.hash01(i, 22) * 70.0)
		var s := 46.0 + 34.0 * Art.hash01(i, 23)
		Art.blob(ci, a, s, s * 0.85, Color("6a9a88").darkened(0.12), i + 50, 0.12, 22)
	for i in 9:
		var a := Vector2(rx + (Art.hash01(i, 24) - 0.5) * 140.0, ry - 196.0 - Art.hash01(i, 25) * 66.0)
		var s := 30.0 + 26.0 * Art.hash01(i, 26)
		Art.blob(ci, a, s, s * 0.85, Color("8fbaa4"), i + 70, 0.12, 22)
	for i in 14:
		Art.ellipse(ci, Vector2(rx + (Art.hash01(i, 27) - 0.5) * 150.0, ry - 190.0 - Art.hash01(i, 28) * 90.0), 4.0, 4.0, Color("4a6fa8"), 0.0, 8)
	var rr := [
		[Vector2(rx - 10, ry), Vector2(rx - 70, ry + 50), Vector2(rx - 150, ry + 70), Vector2(rx - 220, ry + 120)],
		[Vector2(rx + 10, ry), Vector2(rx + 60, ry + 60), Vector2(rx + 120, ry + 90), Vector2(rx + 130, ry + 150)],
		[Vector2(rx, ry), Vector2(rx - 20, ry + 90), Vector2(rx + 20, ry + 150), Vector2(rx - 10, ry + 210)],
		[Vector2(rx - 6, ry), Vector2(rx - 110, ry + 20), Vector2(rx - 200, ry + 30), Vector2(rx - 300, ry + 70)],
	]
	for r in rr:
		Art.taper(ci, PackedVector2Array(r), 12.0, 2.0, Color("d6b07a"))


static func _stump(ci: CanvasItem) -> void:
	# Gốc cây gãy ở giữa bản đồ, rễ thõng xuống đường hầm chính.
	var x := 780.0
	var y := surface_y(x)
	ci.draw_colored_polygon(PackedVector2Array([
		Vector2(x - 26, y + 4), Vector2(x - 16, y - 70), Vector2(x - 20, y - 96), Vector2(x - 6, y - 84),
		Vector2(x + 4, y - 110), Vector2(x + 14, y - 78), Vector2(x + 24, y - 60), Vector2(x + 30, y + 4)]), Color("a89a86"))
	ci.draw_colored_polygon(PackedVector2Array([
		Vector2(x - 20, y + 4), Vector2(x - 11, y - 66), Vector2(x - 2, y - 80), Vector2(x - 4, y + 4)]), Color("c9bba4"))
	for r in [
		[Vector2(x - 14, y), Vector2(x - 40, y + 70), Vector2(x - 60, y + 130)],
		[Vector2(x + 14, y), Vector2(x + 30, y + 80), Vector2(x + 10, y + 150)],
		[Vector2(x, y), Vector2(x - 6, y + 90), Vector2(x - 20, y + 170)],
	]:
		Art.taper(ci, PackedVector2Array(r), 12.0, 3.0, Color("4a3624"))


static func _entrances(ci: CanvasItem) -> void:
	for id in ["ch1", "ch3", "ch4"]:
		var p := point(id)
		Art.ellipse(ci, p + Vector2(0.0, 2.0), 30.0, 10.0, Color("5a3414"), 0.0, 20)
		Art.ellipse(ci, p + Vector2(0.0, 3.0), 24.0, 7.0, Color("2f1a0a"), 0.0, 20)


static func _surface_grass(ci: CanvasItem, x0: float, x1: float) -> void:
	var pts := PackedVector2Array()
	var x := x0
	while x <= x1:
		pts.append(Vector2(x, surface_y(x) + 3.0))
		x += 24.0
	ci.draw_polyline(pts, Color("5f9f3c"), 16.0, true)
	var top := PackedVector2Array()
	for p in pts:
		top.append(p + Vector2(0.0, -6.0))
	ci.draw_polyline(top, Color("86c552"), 8.0, true)
	var i := 0
	x = x0
	while x < x1:
		var y := surface_y(x)
		var h := 12.0 + 18.0 * Art.hash01(i, 31)
		var lean := (Art.hash01(i, 32) - 0.5) * 12.0
		ci.draw_colored_polygon(PackedVector2Array([Vector2(x - 3.0, y + 2.0), Vector2(x + lean, y - h), Vector2(x + 3.0, y + 2.0)]), Color("6fb040") if i % 2 == 0 else Color("4f8f32"))
		if Art.hash01(i, 33) > 0.93:
			var fc: Color = [Color("f7d84a"), Color("f19ac2"), Color("ffffff"), Color("e8643a")][i % 4]
			ci.draw_line(Vector2(x, y), Vector2(x, y - 24.0), Color("4f8f32"), 1.6, true)
			ci.draw_circle(Vector2(x, y - 26.0), 4.0, fc)
		x += 11.0
		i += 1


static func _hanging_roots(ci: CanvasItem) -> void:
	# Rễ sẫm thõng vào đường hầm: tạo cảm giác hang sâu.
	var spots := [Vector2(520, 436), Vector2(640, 438), Vector2(905, 412), Vector2(1075, 438), Vector2(1170, 440), Vector2(310, 392), Vector2(1345, 418)]
	for i in spots.size():
		var p: Vector2 = spots[i]
		var l := 30.0 + 26.0 * Art.hash01(i, 40)
		Art.taper(ci, PackedVector2Array([p + Vector2(0, -26), p + Vector2(4, -26 + l * 0.5), p + Vector2(-3, -26 + l)]), 6.0, 1.5, Color("4a2c12"))


# ------------------------------------------------------------------ phòng

static func _room(ci: CanvasItem, r: Dictionary) -> void:
	var c: Vector2 = r["pos"]
	var rx: float = r["rx"]
	var ry: float = r["ry"]
	var sd: int = r["seed"]
	var kind: String = r["kind"]
	var deep := kind == "deep"
	Art.blob(ci, c, rx + 18.0, ry + 18.0, Color("5a3414"), sd, 0.05)
	Art.blob(ci, c, rx + 9.0, ry + 9.0, Color("c99552"), sd, 0.05)
	var base := Color("e6b272")
	var glow := Color("ffe6ae")
	if deep:
		base = Color("c98a5a")
		glow = Color("ffd2a0")
	elif kind == "garden":
		base = Color("c9b97a")
		glow = Color("f2e8a8")
	for i in 5:
		var k := 1.0 - i * 0.17
		Art.blob(ci, c, rx * k, ry * k, base.lerp(glow, float(i) / 4.0), sd, 0.05)
	# Sàn phòng.
	var fy := c.y + ry * 0.4
	var floor_pts := PackedVector2Array()
	for p in Art.blob_points(c, rx * 0.98, ry * 0.98, sd, 0.05):
		if p.y >= fy:
			floor_pts.append(p)
	if floor_pts.size() > 2:
		ci.draw_colored_polygon(floor_pts, Color("b9793d"))
		ci.draw_line(floor_pts[0], floor_pts[floor_pts.size() - 1], Color("9a6230"), 3.0, true)
	var s := rx / 90.0
	match kind:
		"home":
			_prop_home(ci, c, s, fy)
		"library":
			_prop_library(ci, c, s, fy, sd)
		"dining":
			_prop_dining(ci, c, s, fy, sd)
		"pantry":
			_prop_pantry(ci, c, s, fy, sd)
		"garden":
			_prop_garden(ci, c, s, fy, sd)
		"bedroom":
			_prop_bedroom(ci, c, s, fy)
		"roots":
			_prop_roots(ci, c, s, fy)
		_:
			_prop_deep(ci, c, s, fy)


static func _rect(ci: CanvasItem, p: Vector2, w: float, h: float, col: Color) -> void:
	ci.draw_rect(Rect2(p, Vector2(w, h)), col)


static func _lamp(ci: CanvasItem, p: Vector2, s: float) -> void:
	ci.draw_line(p + Vector2(0, -50.0 * s), p, Color("5a3a1a"), 1.6, true)
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-9, 0) * s, p + Vector2(-4, -11) * s, p + Vector2(4, -11) * s, p + Vector2(9, 0) * s]), Color("e87a3a"))
	ci.draw_circle(p + Vector2(0, 2.0 * s), 3.2 * s, Color("fff0b8"))


static func _table(ci: CanvasItem, p: Vector2, s: float) -> void:
	_rect(ci, p + Vector2(-2, 0) * s, 4.0 * s, 22.0 * s, Color("6b4020"))
	Art.ellipse(ci, p, 24.0 * s, 5.5 * s, Color("8a5a2b"), 0.0, 16)
	Art.ellipse(ci, p + Vector2(0, -1) * s, 21.0 * s, 4.0 * s, Color("a8743a"), 0.0, 16)


static func _bug(ci: CanvasItem, p: Vector2, s: float, sd: int) -> void:
	# Người ở trong phòng: bọ cánh cứng nhỏ, đủ để phòng có sự sống.
	var kind := sd % 3
	var col: Color = [Color("c4452e"), Color("3a5a8a"), Color("6a8a3a")][kind]
	Art.ellipse(ci, p + Vector2(0, -8) * s, 8.0 * s, 9.0 * s, col, 0.0, 14)
	Art.ellipse(ci, p + Vector2(0, -20) * s, 5.5 * s, 5.0 * s, Color("2a1a10"), 0.0, 12)
	ci.draw_circle(p + Vector2(-2, -21) * s, 1.3 * s, Color.WHITE)
	ci.draw_circle(p + Vector2(2, -21) * s, 1.3 * s, Color.WHITE)
	ci.draw_line(p + Vector2(-2, -24) * s, p + Vector2(-6, -31) * s, Color("2a1a10"), 1.2, true)
	ci.draw_line(p + Vector2(2, -24) * s, p + Vector2(6, -31) * s, Color("2a1a10"), 1.2, true)
	if kind == 0:
		for d in [Vector2(-3, -10), Vector2(3, -6), Vector2(2, -13)]:
			ci.draw_circle(p + d * s, 1.4 * s, Color("2a1a10"))
	ci.draw_line(p + Vector2(-3, 0), p + Vector2(-4, -2) * s, Color("2a1a10"), 1.6, true)
	ci.draw_line(p + Vector2(3, 0), p + Vector2(4, -2) * s, Color("2a1a10"), 1.6, true)


static func _shelf(ci: CanvasItem, p: Vector2, w: float, h: float, s: float, sd: int, items: String) -> void:
	_rect(ci, p, w, h, Color("6b4020"))
	_rect(ci, p + Vector2(3, 3) * s, w - 6.0 * s, h - 6.0 * s, Color("8a5a2b"))
	var rows := 3
	for r in rows:
		var ry := p.y + (r + 1) * h / (rows + 0.2) - 1.5
		_rect(ci, Vector2(p.x + 3.0 * s, ry), w - 6.0 * s, 2.5, Color("5a3414"))
		var x := p.x + 5.0 * s
		var k := 0
		while x < p.x + w - 8.0 * s:
			var bw := (4.0 + 4.0 * Art.hash01(sd * 10 + r * 7 + k, 1)) * s
			var bh := (9.0 + 8.0 * Art.hash01(sd * 10 + r * 7 + k, 2)) * s
			var pal := [Color("c4452e"), Color("3a7a8a"), Color("e0b03a"), Color("6a8a3a"), Color("8a4a8a")]
			var col: Color = pal[int(Art.hash01(sd * 10 + r * 7 + k, 3) * 5.0) % 5]
			if items == "jars":
				Art.ellipse(ci, Vector2(x + bw * 0.5, ry - bh * 0.5), bw * 0.6, bh * 0.5, col, 0.0, 10)
			else:
				_rect(ci, Vector2(x, ry - bh), bw, bh, col)
			x += bw + 1.5 * s
			k += 1


static func _prop_home(ci: CanvasItem, c: Vector2, s: float, fy: float) -> void:
	# Giường, bàn có Dế Mèn nhỏ ngồi, tranh treo tường.
	_rect(ci, Vector2(c.x - 92.0 * s, fy - 22.0 * s), 70.0 * s, 8.0 * s, Color("6b4020"))
	_rect(ci, Vector2(c.x - 92.0 * s, fy - 36.0 * s), 70.0 * s, 16.0 * s, Color("5a9aa6"))
	_rect(ci, Vector2(c.x - 92.0 * s, fy - 36.0 * s), 70.0 * s, 4.0 * s, Color("7ab8c2"))
	Art.ellipse(ci, Vector2(c.x - 80.0 * s, fy - 40.0 * s), 12.0 * s, 5.0 * s, Color("f4ecd4"), 0.0, 12)
	_rect(ci, Vector2(c.x - 94.0 * s, fy - 44.0 * s), 4.0 * s, 32.0 * s, Color("6b4020"))
	_table(ci, Vector2(c.x + 30.0 * s, fy - 16.0 * s), s)
	_bug(ci, Vector2(c.x + 62.0 * s, fy + 2.0 * s), s, 4)
	for i in 3:
		_rect(ci, Vector2(c.x - 40.0 * s + i * 22.0 * s, c.y - 50.0 * s + (i % 2) * 6.0 * s), 16.0 * s, 12.0 * s, Color("6b4020"))
		_rect(ci, Vector2(c.x - 38.5 * s + i * 22.0 * s, c.y - 48.5 * s + (i % 2) * 6.0 * s), 13.0 * s, 9.0 * s, [Color("9ac27a"), Color("e0b03a"), Color("c4752e")][i])
	_lamp(ci, Vector2(c.x + 6.0 * s, c.y - 28.0 * s), s)


static func _prop_library(ci: CanvasItem, c: Vector2, s: float, fy: float, sd: int) -> void:
	_shelf(ci, Vector2(c.x - 52.0 * s, c.y - 48.0 * s), 62.0 * s, 70.0 * s, s, sd, "books")
	_rect(ci, Vector2(c.x + 20.0 * s, fy - 22.0 * s), 28.0 * s, 20.0 * s, Color("a8452e"))
	_rect(ci, Vector2(c.x + 20.0 * s, fy - 34.0 * s), 8.0 * s, 14.0 * s, Color("8a3524"))
	_bug(ci, Vector2(c.x + 36.0 * s, fy - 8.0 * s), s, sd)
	_lamp(ci, Vector2(c.x + 4.0 * s, c.y - 34.0 * s), s)


static func _prop_dining(ci: CanvasItem, c: Vector2, s: float, fy: float, sd: int) -> void:
	_table(ci, Vector2(c.x, fy - 14.0 * s), s * 1.15)
	_bug(ci, Vector2(c.x - 32.0 * s, fy + 2.0 * s), s, sd)
	_bug(ci, Vector2(c.x + 32.0 * s, fy + 2.0 * s), s, sd + 1)
	_rect(ci, Vector2(c.x - 12.0 * s, fy - 24.0 * s), 8.0 * s, 8.0 * s, Color("f4ecd4"))
	Art.ellipse(ci, Vector2(c.x + 12.0 * s, fy - 22.0 * s), 6.0 * s, 3.0 * s, Color("e0b03a"), 0.0, 10)
	_lamp(ci, Vector2(c.x, c.y - 30.0 * s), s)
	for i in 3:
		_rect(ci, Vector2(c.x - 54.0 * s + i * 40.0 * s, c.y - 46.0 * s), 14.0 * s, 11.0 * s, [Color("9ac27a"), Color("e0b03a"), Color("c4752e")][i])


static func _prop_pantry(ci: CanvasItem, c: Vector2, s: float, fy: float, sd: int) -> void:
	_shelf(ci, Vector2(c.x - 56.0 * s, c.y - 44.0 * s), 58.0 * s, 66.0 * s, s, sd, "jars")
	for i in 2:
		Art.ellipse(ci, Vector2(c.x + 22.0 * s + i * 16.0 * s, fy - 8.0 * s), 11.0 * s, 10.0 * s, Color("c9a86a"), 0.0, 12)
		_rect(ci, Vector2(c.x + 18.0 * s + i * 16.0 * s, fy - 20.0 * s), 8.0 * s, 4.0 * s, Color("8a6a3a"))
	_lamp(ci, Vector2(c.x + 10.0 * s, c.y - 30.0 * s), s)


static func _prop_garden(ci: CanvasItem, c: Vector2, s: float, fy: float, sd: int) -> void:
	for i in 4:
		var px := c.x - 60.0 * s + i * 38.0 * s
		_rect(ci, Vector2(px - 7.0 * s, fy - 12.0 * s), 14.0 * s, 12.0 * s, Color("b05a2e"))
		for l in 4:
			var a := -PI * 0.5 + (l - 1.5) * 0.55
			Art.ellipse(ci, Vector2(px, fy - 14.0 * s) + Vector2.from_angle(a) * 14.0 * s, 5.0 * s, 13.0 * s, Color("5fa84a").lerp(Color("8ac85a"), Art.hash01(i * 4 + l, sd)), a + PI * 0.5, 10)
	_lamp(ci, Vector2(c.x, c.y - 36.0 * s), s)


static func _prop_bedroom(ci: CanvasItem, c: Vector2, s: float, fy: float) -> void:
	_rect(ci, Vector2(c.x - 50.0 * s, fy - 20.0 * s), 78.0 * s, 8.0 * s, Color("6b4020"))
	_rect(ci, Vector2(c.x - 50.0 * s, fy - 34.0 * s), 78.0 * s, 16.0 * s, Color("c4752e"))
	_rect(ci, Vector2(c.x - 50.0 * s, fy - 34.0 * s), 78.0 * s, 4.0 * s, Color("e0954a"))
	Art.ellipse(ci, Vector2(c.x - 38.0 * s, fy - 38.0 * s), 11.0 * s, 5.0 * s, Color("f4ecd4"), 0.0, 12)
	_rect(ci, Vector2(c.x - 52.0 * s, fy - 42.0 * s), 4.0 * s, 30.0 * s, Color("6b4020"))
	_lamp(ci, Vector2(c.x + 40.0 * s, c.y - 30.0 * s), s)


static func _prop_roots(ci: CanvasItem, c: Vector2, s: float, fy: float) -> void:
	# Phòng dưới rễ cây: võng, đèn lồng, rễ cuốn quanh.
	ci.draw_line(Vector2(c.x - 70.0 * s, c.y - 10.0 * s), Vector2(c.x + 20.0 * s, c.y - 6.0 * s), Color("5a3414"), 2.0, true)
	var sag := PackedVector2Array([Vector2(c.x - 70.0 * s, c.y - 10.0 * s), Vector2(c.x - 25.0 * s, c.y + 14.0 * s), Vector2(c.x + 20.0 * s, c.y - 6.0 * s)])
	Art.tube(ci, sag, 8.0 * s, Color("b0452e"))
	_lamp(ci, Vector2(c.x + 40.0 * s, c.y - 28.0 * s), s * 1.2)
	Art.taper(ci, PackedVector2Array([Vector2(c.x + 70.0 * s, c.y - 56.0 * s), Vector2(c.x + 56.0 * s, c.y - 10.0 * s), Vector2(c.x + 64.0 * s, fy)]), 8.0 * s, 2.0, Color("5a3414"))
	Art.taper(ci, PackedVector2Array([Vector2(c.x - 80.0 * s, c.y - 50.0 * s), Vector2(c.x - 60.0 * s, c.y - 20.0 * s), Vector2(c.x - 74.0 * s, fy)]), 7.0 * s, 2.0, Color("5a3414"))


static func _prop_deep(ci: CanvasItem, c: Vector2, s: float, fy: float) -> void:
	# Phòng sâu nhất: tinh thể và nấm phát sáng, hợp với chương bất tận.
	var cols := [Color("7ad7e8"), Color("a8e0f0"), Color("f5b6e0")]
	for i in 5:
		var bx := c.x - 62.0 * s + i * 30.0 * s
		var h := (26.0 + 24.0 * Art.hash01(i, 50)) * s
		var col: Color = cols[i % 3]
		ci.draw_colored_polygon(PackedVector2Array([Vector2(bx - 8.0 * s, fy), Vector2(bx - 2.0 * s, fy - h), Vector2(bx + 6.0 * s, fy - h * 0.8), Vector2(bx + 9.0 * s, fy)]), col.darkened(0.2))
		ci.draw_colored_polygon(PackedVector2Array([Vector2(bx - 6.0 * s, fy), Vector2(bx - 2.0 * s, fy - h), Vector2(bx + 2.0 * s, fy - h * 0.85), Vector2(bx + 1.0 * s, fy)]), col)
	for i in 3:
		var mx := c.x - 40.0 * s + i * 40.0 * s
		_rect(ci, Vector2(mx - 2.0 * s, fy - 14.0 * s), 4.0 * s, 14.0 * s, Color("f4ecd4"))
		Art.ellipse(ci, Vector2(mx, fy - 15.0 * s), 11.0 * s, 6.0 * s, Color("d8528a"), 0.0, 12)
		ci.draw_circle(Vector2(mx - 3.0 * s, fy - 17.0 * s), 1.6 * s, Color("fff0f6"))
	_lamp(ci, Vector2(c.x, c.y - 36.0 * s), s * 1.2)


# ------------------------------------------------------------------ lớp động

## Ánh sáng nhấp nháy trong phòng, hạt bụi, nút chương. `info[i]` có
## {unlocked: bool, stars: int, best: float}; `selected` là chương đang chọn (-1 nếu không có).
static func draw_dynamic(ci: CanvasItem, font: Font, t: float, info: Array, selected: int) -> void:
	for r in ROOMS:
		var c: Vector2 = r["pos"]
		var fl := 0.85 + 0.15 * sin(t * 6.0 + float(r["seed"]) * 2.3) * sin(t * 2.1 + float(r["seed"]))
		for g in 4:
			ci.draw_circle(c + Vector2(0, -8), (float(r["rx"]) * 0.9 - g * 12.0) * fl, Color(1.0, 0.86, 0.5, 0.05 + g * 0.012))
	# Hạt bụi bay trong đường hầm.
	for i in 40:
		var x := 120.0 + Art.hash01(i, 60) * 1400.0 + sin(t * 0.3 + i) * 14.0
		var y := 395.0 + Art.hash01(i, 61) * 70.0 + sin(t * 0.7 + i * 1.7) * 10.0
		ci.draw_circle(Vector2(x, y), 1.6, Color(1, 0.95, 0.75, 0.35 + 0.25 * sin(t * 2.0 + i)))
	for i in info.size():
		_token(ci, font, t, i, info[i], i == selected)


static func _token(ci: CanvasItem, font: Font, t: float, i: int, st: Dictionary, selected: bool) -> void:
	var p := token_pos(i)
	var unlocked: bool = st["unlocked"]
	var stars: int = st["stars"]
	var done := stars > 0
	var surface := p.y < 300.0
	var pulse := 1.0 + 0.06 * sin(t * 4.0 + i)
	if surface:
		# Cột gỗ cắm xuống cửa hang.
		var ground := point(chapter_id(i))
		ci.draw_line(Vector2(p.x, ground.y - 6.0), Vector2(p.x, p.y + 22.0), Color("5a3414"), 8.0, true)
		ci.draw_line(Vector2(p.x - 2.0, ground.y - 6.0), Vector2(p.x - 2.0, p.y + 22.0), Color("8a5a2b"), 3.0, true)
	var ring := Color("d8d2c4")
	var face := Color("a8a296")
	if unlocked:
		ring = Color("f2a63a")
		face = Color("fff3d0")
	if done:
		ring = Color("f7d24a")
	var r := TOKEN_R * (pulse if unlocked and not done else 1.0)
	if selected:
		ci.draw_circle(p, r + 14.0, Color(1, 0.95, 0.6, 0.35))
	ci.draw_circle(p + Vector2(0, 4), r + 4.0, Color(0, 0, 0, 0.3))
	ci.draw_circle(p, r + 4.0, Color("4a2a10"))
	ci.draw_circle(p, r, ring)
	ci.draw_circle(p, r - 6.0, face)
	var num := str(i + 1)
	if Chapters.is_endless(i):
		# Ký hiệu vô cực: hai vòng tròn nối nhau.
		ci.draw_arc(p + Vector2(-8, 0), 8.0, 0.0, TAU, 20, Color("5a3414"), 3.0, true)
		ci.draw_arc(p + Vector2(8, 0), 8.0, 0.0, TAU, 20, Color("5a3414"), 3.0, true)
	elif unlocked:
		var sz := 34
		var tw := font.get_string_size(num, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
		ci.draw_string(font, p + Vector2(-tw * 0.5, 12.0), num, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, Color("5a3414"))
	else:
		# Ổ khóa.
		ci.draw_rect(Rect2(p + Vector2(-9, -2), Vector2(18, 14)), Color("6e6a60"))
		ci.draw_arc(p + Vector2(0, -2), 7.0, PI, TAU, 12, Color("6e6a60"), 3.2, true)
	# Sao đã đạt, treo dưới nút.
	for k in 3:
		var sp := p + Vector2((k - 1) * 24.0, r + 20.0)
		Art.star(ci, sp, 10.0, Color("f7d24a") if k < stars else Color(0, 0, 0, 0.35))
	# Tên chương.
	var label := Lang.t("ch%d_name" % (i + 1))
	var fs := 24
	var lw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var lp := p + Vector2(-lw * 0.5, -r - 14.0)
	if not surface:
		lp = p + Vector2(-lw * 0.5, r + 58.0)
	ci.draw_string_outline(font, lp, label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, Color(0.15, 0.08, 0.03, 0.9))
	ci.draw_string(font, lp, label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("fff6dc") if unlocked else Color("d8d2c4"))
