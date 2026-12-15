class_name Art
## Đồ họa vẽ bằng code (không dùng ảnh): hàm vẽ dùng chung, Dế Mèn, Chị Cốc,
## vật cản và phông nền của phần chạy. Bản đồ nằm ở map_art.gd.
## Mọi hàm gọi `ci.draw_*`, nên chỉ dùng được trong _draw của một CanvasItem.

const OUTLINE := Color("2b1608")

## Phép biến đổi nền của lớp đang vẽ (ví dụ bản đồ thu phóng, rung màn hình).
## Hàm vẽ nhân vật nhân thêm vào đây thay vì ghi đè.
static var base_xf := Transform2D.IDENTITY


static func hash01(i: int, salt: int = 0) -> float:
	return fposmod(sin(float(i) * 12.9898 + float(salt) * 78.233) * 43758.5453, 1.0)


static func ellipse(ci: CanvasItem, c: Vector2, rx: float, ry: float, col: Color, rot: float = 0.0, n: int = 24) -> void:
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * float(i) / float(n)
		pts.append(Vector2(cos(a) * rx, sin(a) * ry).rotated(rot) + c)
	ci.draw_colored_polygon(pts, col)


## Hình elip có viền nhấp nhô, dùng cho hang, tán cây, đá.
static func blob(ci: CanvasItem, c: Vector2, rx: float, ry: float, col: Color, seed_value: int, wob: float = 0.1, n: int = 32) -> void:
	ci.draw_colored_polygon(blob_points(c, rx, ry, seed_value, wob, n), col)


static func blob_points(c: Vector2, rx: float, ry: float, seed_value: int, wob: float = 0.1, n: int = 32) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var ph := hash01(seed_value) * TAU
	for i in n:
		var a := TAU * float(i) / float(n)
		var r := 1.0 + wob * sin(a * 3.0 + ph) + wob * 0.6 * sin(a * 5.0 + ph * 2.1)
		pts.append(c + Vector2(cos(a) * rx * r, sin(a) * ry * r))
	return pts


static func vgrad(ci: CanvasItem, rect: Rect2, top: Color, bottom: Color) -> void:
	var p := rect.position
	var s := rect.size
	ci.draw_polygon(
		PackedVector2Array([p, p + Vector2(s.x, 0.0), p + s, p + Vector2(0.0, s.y)]),
		PackedColorArray([top, top, bottom, bottom]))


## Đường cong mượt đi qua các điểm (Catmull-Rom).
static func curve(pts: PackedVector2Array, steps: int = 8) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := pts.size()
	if n < 3:
		return pts
	for i in n - 1:
		var p0 := pts[maxi(i - 1, 0)]
		var p1 := pts[i]
		var p2 := pts[i + 1]
		var p3 := pts[mini(i + 2, n - 1)]
		for s in steps:
			var t := float(s) / float(steps)
			var t2 := t * t
			var t3 := t2 * t
			out.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	out.append(pts[n - 1])
	return out


## Ống dày đầu tròn: đường hầm, thân cây.
static func tube(ci: CanvasItem, pts: PackedVector2Array, width: float, col: Color) -> void:
	var path := curve(pts)
	ci.draw_polyline(path, col, width, true)
	ci.draw_circle(path[0], width * 0.5, col)
	ci.draw_circle(path[path.size() - 1], width * 0.5, col)


## Nét thon dần từ w0 đến w1: rễ cây, cành.
static func taper(ci: CanvasItem, pts: PackedVector2Array, w0: float, w1: float, col: Color) -> void:
	var path := curve(pts, 6)
	var n := path.size()
	for i in n - 1:
		var w := lerpf(w0, w1, float(i) / float(n - 1))
		ci.draw_line(path[i], path[i + 1], col, maxf(w, 1.0), true)
		ci.draw_circle(path[i], maxf(w, 1.0) * 0.5, col)


static func star(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var rr := r if i % 2 == 0 else r * 0.45
		var a := -PI * 0.5 + TAU * float(i) / 10.0
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	ci.draw_colored_polygon(pts, col)


# ---------------------------------------------------------------- nhân vật

static func _part(ci: CanvasItem, c: Vector2, rx: float, ry: float, col: Color, rot: float = 0.0) -> void:
	ellipse(ci, c, rx + 1.8, ry + 1.8, OUTLINE, rot, 20)
	ellipse(ci, c, rx, ry, col, rot, 20)


## Dế Mèn quay mặt sang phải. (x, feet_y) là điểm giữa hai chân.
static func player(ci: CanvasItem, x: float, feet_y: float, crouch: bool, air: bool, t: float, scale_f: float = 1.0, flip: bool = false) -> void:
	var sy := 0.62 if crouch else 1.0
	var sx := 1.15 if crouch else 1.0
	if flip:
		sx = -sx
	ci.draw_set_transform_matrix(base_xf * Transform2D(0.0, Vector2(sx, sy) * scale_f, 0.0, Vector2(x, feet_y)))
	var body := Color("7a3a14")
	var body_hi := Color("a85a26")
	var wing := Color("4a220b")
	var leg := Color("3d1c08")
	var swing := 0.0 if air else sin(t * 22.0) * 7.0
	var flap := sin(t * 40.0) * 3.0 if air else 0.0
	# Chân sau to khỏe: đùi, cẳng.
	var knee := Vector2(-22.0, -32.0 if not air else -26.0)
	var foot := Vector2(-30.0 + swing * 0.6, -2.0 if not air else -8.0)
	ci.draw_polyline(PackedVector2Array([Vector2(-8.0, -18.0), knee]), OUTLINE, 10.5, true)
	ci.draw_polyline(PackedVector2Array([knee, foot]), OUTLINE, 7.0, true)
	ci.draw_polyline(PackedVector2Array([Vector2(-8.0, -18.0), knee]), leg, 7.5, true)
	ci.draw_polyline(PackedVector2Array([knee, foot]), leg, 4.0, true)
	# Chân giữa và chân trước.
	ci.draw_polyline(PackedVector2Array([Vector2(4.0, -15.0), Vector2(2.0 - swing, -1.0 if not air else -9.0)]), leg, 4.0, true)
	ci.draw_polyline(PackedVector2Array([Vector2(16.0, -15.0), Vector2(22.0 + swing, -1.0 if not air else -10.0)]), leg, 4.0, true)
	# Cánh dài phủ lưng.
	ci.draw_colored_polygon(PackedVector2Array([
		Vector2(0.0, -28.0), Vector2(-26.0, -34.0 - flap), Vector2(-46.0, -26.0 - flap * 0.5),
		Vector2(-40.0, -19.0), Vector2(-6.0, -20.0)]), wing)
	ci.draw_polyline(PackedVector2Array([Vector2(-2.0, -26.0), Vector2(-40.0, -25.0 - flap * 0.5)]), body_hi, 1.5, true)
	# Thân, ngực, đầu.
	_part(ci, Vector2(-8.0, -20.0), 22.0, 11.0, body)
	_part(ci, Vector2(13.0, -24.0), 12.0, 10.0, body_hi)
	_part(ci, Vector2(28.0, -26.0), 10.0, 9.0, Color("8c4620"))
	ellipse(ci, Vector2(26.0, -30.0), 5.0, 2.5, Color("c47a3c"), -0.4, 12)
	# Mắt.
	ci.draw_circle(Vector2(32.0, -29.0), 3.6, Color.WHITE)
	ci.draw_circle(Vector2(33.2, -29.0), 1.9, Color("111111"))
	ci.draw_line(Vector2(36.0, -22.0), Vector2(38.5, -23.0), OUTLINE, 1.6, true)
	# Hai chiếc râu dài.
	var w := sin(t * 6.0) * 3.0
	ci.draw_polyline(curve(PackedVector2Array([Vector2(33.0, -33.0), Vector2(48.0, -48.0 + w), Vector2(66.0, -50.0 - w)])), OUTLINE, 2.2, true)
	ci.draw_polyline(curve(PackedVector2Array([Vector2(29.0, -34.0), Vector2(38.0, -54.0 - w), Vector2(54.0, -64.0 + w)])), OUTLINE, 2.2, true)
	ci.draw_set_transform_matrix(base_xf)


## Chị Cốc nhìn nghiêng, quay mặt sang phải. (head_x) là tâm đầu.
static func cuoc(ci: CanvasItem, head_x: float, ground_y: float, t: float) -> void:
	var dark := Color("1d2536")
	var mid := Color("2e3a52")
	var hy := ground_y - 92.0 + sin(t * 7.0) * 5.0
	var flap := sin(t * 9.0)
	# Cánh phía sau.
	ci.draw_colored_polygon(PackedVector2Array([
		Vector2(head_x - 150.0, hy + 40.0), Vector2(head_x - 230.0, hy - 80.0 - flap * 40.0),
		Vector2(head_x - 120.0, hy - 60.0 - flap * 20.0), Vector2(head_x - 60.0, hy + 30.0)]), mid)
	# Thân và cổ.
	ellipse(ci, Vector2(head_x - 170.0, ground_y - 45.0), 100.0, 55.0, dark, -0.12, 28)
	taper(ci, PackedVector2Array([
		Vector2(head_x - 140.0, ground_y - 60.0), Vector2(head_x - 105.0, hy + 70.0),
		Vector2(head_x - 40.0, hy + 8.0), Vector2(head_x - 8.0, hy)]), 52.0, 30.0, dark)
	# Chỏm lông sau đầu.
	for i in 3:
		ci.draw_colored_polygon(PackedVector2Array([
			Vector2(head_x - 20.0, hy - 12.0), Vector2(head_x - 52.0 - i * 10.0, hy - 30.0 - i * 6.0 + sin(t * 8.0 + i) * 3.0),
			Vector2(head_x - 28.0, hy + 2.0)]), mid)
	ellipse(ci, Vector2(head_x, hy), 36.0, 26.0, dark, 0.0, 24)
	# Mỏ dài có móc.
	ci.draw_colored_polygon(PackedVector2Array([
		Vector2(head_x + 24.0, hy - 10.0), Vector2(head_x + 124.0, hy - 2.0), Vector2(head_x + 132.0, hy + 16.0),
		Vector2(head_x + 118.0, hy + 10.0), Vector2(head_x + 24.0, hy + 14.0)]), Color("e8a72b"))
	ci.draw_line(Vector2(head_x + 28.0, hy + 3.0), Vector2(head_x + 118.0, hy + 5.0), Color("a8741a"), 2.0, true)
	# Mắt.
	ci.draw_circle(Vector2(head_x + 8.0, hy - 8.0), 8.5, Color("f5e6b0"))
	ci.draw_circle(Vector2(head_x + 10.0, hy - 8.0), 5.0, Color("d93a2e"))
	ci.draw_circle(Vector2(head_x + 11.0, hy - 8.0), 2.4, Color("111111"))


# ---------------------------------------------------------------- vật cản và nhặt

static func obstacle(ci: CanvasItem, o: Dictionary, sx: float, ground_y: float, t: float, pal: Dictionary) -> void:
	var w: float = o["w"]
	var kind: int = o["kind"]
	var faded: bool = o["hit"]
	var a := 0.55 if faded else 1.0
	match kind:
		Chapters.Kind.ROCK:
			var pts := PackedVector2Array([
				Vector2(sx - 2.0, ground_y), Vector2(sx + 2.0, ground_y - 24.0), Vector2(sx + 12.0, ground_y - 40.0),
				Vector2(sx + 30.0, ground_y - 46.0), Vector2(sx + 44.0, ground_y - 30.0), Vector2(sx + w + 2.0, ground_y)])
			ci.draw_colored_polygon(pts, Color(OUTLINE, a))
			ci.draw_colored_polygon(PackedVector2Array([
				Vector2(sx + 2.0, ground_y - 2.0), Vector2(sx + 5.0, ground_y - 23.0), Vector2(sx + 14.0, ground_y - 37.0),
				Vector2(sx + 30.0, ground_y - 42.0), Vector2(sx + 41.0, ground_y - 29.0), Vector2(sx + w - 2.0, ground_y - 2.0)]), Color(Color("9a948a"), a))
			ci.draw_colored_polygon(PackedVector2Array([
				Vector2(sx + 12.0, ground_y - 34.0), Vector2(sx + 30.0, ground_y - 40.0), Vector2(sx + 26.0, ground_y - 28.0),
				Vector2(sx + 14.0, ground_y - 26.0)]), Color(Color("c4beb2"), a))
			ellipse(ci, Vector2(sx + 38.0, ground_y - 8.0), 9.0, 4.0, Color(Color("6e9a4a"), a), 0.0, 10)
		Chapters.Kind.THORN:
			var c: Color = pal["deco"]
			c = c.darkened(0.35)
			var n := 6
			for i in n:
				var bx := sx + w * (float(i) + 0.5) / float(n)
				var th := 26.0 + 10.0 * hash01(i, int(o["x"]))
				var lean := (hash01(i, 7) - 0.5) * 8.0
				ci.draw_colored_polygon(PackedVector2Array([
					Vector2(bx - 8.0, ground_y), Vector2(bx + lean, ground_y - th - 3.0), Vector2(bx + 8.0, ground_y)]), Color(OUTLINE, a))
				ci.draw_colored_polygon(PackedVector2Array([
					Vector2(bx - 6.0, ground_y), Vector2(bx + lean, ground_y - th), Vector2(bx + 6.0, ground_y)]), Color(c, a))
		Chapters.Kind.PUDDLE:
			var cx := sx + w * 0.5
			ellipse(ci, Vector2(cx, ground_y + 6.0), w * 0.5 + 6.0, 15.0, Color(OUTLINE, 0.55 * a), 0.0, 28)
			ellipse(ci, Vector2(cx, ground_y + 5.0), w * 0.5, 12.0, Color("5ea8d0"), 0.0, 28)
			ellipse(ci, Vector2(cx - 10.0, ground_y + 3.0), w * 0.38, 7.0, Color("8cc8e6"), 0.0, 24)
			var r := fposmod(t * 0.8, 1.0)
			ci.draw_arc(Vector2(cx + 20.0, ground_y + 5.0), 6.0 + r * 28.0, 0.0, TAU, 24, Color(1, 1, 1, 0.55 * (1.0 - r)), 1.8, true)
			ci.draw_arc(Vector2(cx - 30.0, ground_y + 6.0), 4.0 + fposmod(r + 0.5, 1.0) * 24.0, 0.0, TAU, 24, Color(1, 1, 1, 0.4 * (1.0 - fposmod(r + 0.5, 1.0))), 1.6, true)
		Chapters.Kind.DRAGONFLY:
			var cx := sx + w * 0.5
			var cy := ground_y - 62.0 + sin(t * 5.0 + sx * 0.01) * 4.0
			var wy := sin(t * 55.0)
			for k in 2:
				var off := -8.0 + k * 16.0
				ellipse(ci, Vector2(cx + off, cy - 8.0 - wy * 3.0), 17.0, 5.0 + absf(wy) * 4.0, Color(0.8, 0.95, 1.0, 0.55 * a), -0.25, 14)
				ellipse(ci, Vector2(cx + off, cy + 7.0 + wy * 3.0), 17.0, 5.0 + absf(wy) * 4.0, Color(0.8, 0.95, 1.0, 0.45 * a), 0.25, 14)
			ci.draw_line(Vector2(cx + 20.0, cy), Vector2(cx - 34.0, cy + 2.0), Color(OUTLINE, a), 7.0, true)
			ci.draw_line(Vector2(cx + 20.0, cy), Vector2(cx - 34.0, cy + 2.0), Color(Color("e0503a"), a), 4.5, true)
			ci.draw_circle(Vector2(cx + 22.0, cy - 1.0), 8.0, Color(OUTLINE, a))
			ci.draw_circle(Vector2(cx + 22.0, cy - 1.0), 6.4, Color(Color("2aa7a0"), a))
			ci.draw_circle(Vector2(cx + 25.0, cy - 3.0), 3.0, Color(Color("f6f6e0"), a))
		_:
			var cx := sx + w * 0.5
			var bottom := ground_y - 36.0
			var wy := bottom - 40.0 + sin(t * 3.0 + sx * 0.02) * 3.0
			ci.draw_line(Vector2(cx, -10.0), Vector2(cx, wy), Color(0.95, 0.95, 0.9, 0.9 * a), 2.0, true)
			var rad := 27.0
			for ring in 3:
				var rr := rad * float(ring + 1) / 3.0
				var pts := PackedVector2Array()
				for i in 9:
					var an := TAU * float(i) / 8.0
					pts.append(Vector2(cx, wy) + Vector2(cos(an), sin(an)) * rr)
				ci.draw_polyline(pts, Color(1, 1, 1, 0.75 * a), 1.4, true)
			for i in 8:
				var an := TAU * float(i) / 8.0
				ci.draw_line(Vector2(cx, wy), Vector2(cx, wy) + Vector2(cos(an), sin(an)) * rad, Color(1, 1, 1, 0.75 * a), 1.4, true)
			# Chú nhện nhỏ ở giữa mạng.
			ci.draw_circle(Vector2(cx, wy + 2.0), 7.0, Color(Color("241a1a"), a))
			ci.draw_circle(Vector2(cx, wy - 5.0), 4.2, Color(Color("241a1a"), a))
			for i in 4:
				var ly := wy + 2.0 - 4.0 + i * 3.0
				ci.draw_line(Vector2(cx - 5.0, ly), Vector2(cx - 14.0, ly + 5.0 + sin(t * 8.0 + i) * 2.0), Color(Color("241a1a"), a), 1.4, true)
				ci.draw_line(Vector2(cx + 5.0, ly), Vector2(cx + 14.0, ly + 5.0 + sin(t * 8.0 + i + 1.0) * 2.0), Color(Color("241a1a"), a), 1.4, true)
			ci.draw_circle(Vector2(cx - 1.8, wy - 6.0), 1.0, Color("ff5a4a"))
			ci.draw_circle(Vector2(cx + 1.8, wy - 6.0), 1.0, Color("ff5a4a"))


static func dew(ci: CanvasItem, p: Vector2, t: float) -> void:
	var c := p + Vector2(0.0, sin(t * 4.0 + p.x * 0.02) * 2.5)
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-6.0, -2.0), c + Vector2(0.0, -15.0), c + Vector2(6.0, -2.0)]), Color("5fb8d8"))
	ci.draw_circle(c, 8.0, Color("5fb8d8"))
	ci.draw_circle(c, 6.3, Color("bff0ff"))
	ci.draw_circle(c + Vector2(-2.2, -2.2), 2.2, Color(1, 1, 1, 0.95))


static func finish_gate(ci: CanvasItem, sx: float, ground_y: float, t: float) -> void:
	for side in 2:
		var px := sx - 60.0 + side * 120.0
		ci.draw_rect(Rect2(px - 5.0, ground_y - 150.0, 10.0, 150.0), Color("6b3f1d"))
	ci.draw_line(Vector2(sx - 60.0, ground_y - 140.0), Vector2(sx + 60.0, ground_y - 140.0), Color("6b3f1d"), 7.0, true)
	for i in 8:
		var fx := sx - 56.0 + i * 16.0
		var sway := sin(t * 3.0 + i) * 3.0
		var col := Color("e8503a") if i % 2 == 0 else Color("f5c542")
		ci.draw_colored_polygon(PackedVector2Array([Vector2(fx, ground_y - 138.0), Vector2(fx + 14.0, ground_y - 138.0), Vector2(fx + 7.0 + sway, ground_y - 112.0)]), col)


# ---------------------------------------------------------------- phông nền phần chạy

static func background(ci: CanvasItem, pal: Dictionary, scroll: float, w: float, h: float, ground_y: float, t: float) -> void:
	var underground: bool = pal["deco_kind"] == Chapters.DECO_ROOTS
	vgrad(ci, Rect2(0.0, 0.0, w, ground_y), pal["sky_top"], pal["sky_bottom"])
	if not underground:
		var sun: Color = pal["sun"]
		var sc := Vector2(w * 0.78, ground_y * 0.3)
		for i in 4:
			ci.draw_circle(sc, 90.0 - i * 18.0, Color(sun, 0.12 + i * 0.1))
		for i in 4:
			var cx := fposmod(i * 330.0 - t * 6.0 - scroll * 0.03, w + 300.0) - 150.0
			var cy := 60.0 + (i % 2) * 55.0
			for k in 3:
				ellipse(ci, Vector2(cx + k * 34.0, cy + (k % 2) * 8.0), 46.0 - k * 6.0, 18.0, Color(1, 1, 1, 0.6), 0.0, 16)
	_hills(ci, scroll * 0.12, w, ground_y, 120.0, 0.008, pal["far"], underground)
	_hills(ci, scroll * 0.25, w, ground_y, 62.0, 0.013, pal["mid"], underground)
	_deco(ci, pal, scroll, w, ground_y, t)
	if underground:
		# Trần hầm: đất sẫm nhấp nhô, điểm vài viên đá.
		var ceil_pts := PackedVector2Array()
		var cx := 0.0
		while cx <= w + 24.0:
			var u := (cx + scroll * 0.5) * 0.011
			ceil_pts.append(Vector2(cx, 46.0 + 20.0 * sin(u) + 10.0 * sin(u * 2.9 + 0.7)))
			cx += 24.0
		ceil_pts.append(Vector2(w + 24.0, -10.0))
		ceil_pts.append(Vector2(0.0, -10.0))
		ci.draw_colored_polygon(ceil_pts, Color("2e1a0c"))
		var cs := int(floor(scroll * 0.5 / 70.0))
		for k in int(w / 70.0) + 3:
			var ci_idx := cs + k
			var px := ci_idx * 70.0 - scroll * 0.5 + 30.0 * hash01(ci_idx, 31)
			ellipse(ci, Vector2(px, 8.0 + 26.0 * hash01(ci_idx, 32)), 7.0 + 8.0 * hash01(ci_idx, 33), 5.0, Color(0.55, 0.5, 0.44, 0.5), 0.0, 10)
	# Mặt đất.
	if underground:
		ci.draw_rect(Rect2(0.0, ground_y, w, h - ground_y), pal["ground"])
		ci.draw_rect(Rect2(0.0, ground_y + 14.0, w, h - ground_y - 14.0), pal["ground_dark"])
		ci.draw_rect(Rect2(0.0, ground_y, w, 5.0), Color(1, 1, 1, 0.18))
	else:
		# Mặt cắt đất như trên bản đồ: lớp cỏ mỏng, dưới là đất sẫm có đá và rễ.
		var soil_h := h - ground_y
		vgrad(ci, Rect2(0.0, ground_y + 10.0, w, soil_h - 10.0), Color("86552a"), Color("2f180a"))
		ci.draw_rect(Rect2(0.0, ground_y, w, 16.0), pal["ground"])
		ci.draw_rect(Rect2(0.0, ground_y + 12.0, w, 5.0), pal["ground_dark"])
		ci.draw_rect(Rect2(0.0, ground_y, w, 4.0), Color(1, 1, 1, 0.2))
		var s0 := int(floor(scroll / 90.0))
		for k in int(w / 90.0) + 3:
			var si := s0 + k
			var sx := si * 90.0 - scroll + 40.0 * hash01(si, 21)
			var sy := ground_y + 26.0 + (soil_h - 34.0) * hash01(si, 22)
			var sr := 4.0 + 8.0 * hash01(si, 23)
			ellipse(ci, Vector2(sx, sy), sr * 1.3, sr, Color(0.62, 0.58, 0.54, 0.55), hash01(si, 24) * 3.0, 10)
			ellipse(ci, Vector2(sx - sr * 0.25, sy - sr * 0.25), sr * 0.7, sr * 0.5, Color(0.85, 0.8, 0.74, 0.35), 0.0, 8)
		var r0 := int(floor(scroll / 260.0))
		for k in int(w / 260.0) + 3:
			var ri := r0 + k
			var rx := ri * 260.0 - scroll + 100.0 * hash01(ri, 25)
			taper(ci, PackedVector2Array([
				Vector2(rx, ground_y + 14.0), Vector2(rx + 14.0, ground_y + 40.0),
				Vector2(rx - 10.0, ground_y + 62.0), Vector2(rx + 6.0, minf(ground_y + 90.0, h))]), 9.0, 1.5, Color("d6b07a"))
	var gd: Color = pal["ground_dark"]
	var step := 46.0
	var i0 := int(floor(scroll / step))
	for k in int(w / step) + 3:
		var idx := i0 + k
		var gx := idx * step - scroll
		if underground:
			var pr := 4.0 + 5.0 * hash01(idx, 3)
			ellipse(ci, Vector2(gx, ground_y + 24.0 + 22.0 * hash01(idx, 4)), pr * 1.6, pr, Color(gd, 0.9).darkened(0.12), 0.0, 10)
		else:
			var bh := 10.0 + 12.0 * hash01(idx, 1)
			ci.draw_colored_polygon(PackedVector2Array([
				Vector2(gx - 5.0, ground_y + 2.0), Vector2(gx + (hash01(idx, 2) - 0.5) * 10.0, ground_y - bh), Vector2(gx + 5.0, ground_y + 2.0)]), pal["ground"].lightened(0.1))


static func _hills(ci: CanvasItem, off: float, w: float, ground_y: float, amp: float, freq: float, col: Color, underground: bool) -> void:
	var pts := PackedVector2Array()
	var x := 0.0
	while x <= w + 20.0:
		var u := (x + off) * freq
		var y := ground_y - amp * (0.55 + 0.3 * sin(u) + 0.15 * sin(u * 2.7 + 1.3))
		pts.append(Vector2(x, y))
		x += 20.0
	pts.append(Vector2(w + 20.0, ground_y))
	pts.append(Vector2(0.0, ground_y))
	ci.draw_colored_polygon(pts, col)
	if not underground:
		# Nét chéo mảnh làm đồi có vân như tranh minh họa.
		var i0 := int(floor(off / 28.0))
		for k in int(w / 28.0) + 2:
			var idx := i0 + k
			var lx := idx * 28.0 - off
			var u := (lx + off) * freq
			var top := ground_y - amp * (0.55 + 0.3 * sin(u) + 0.15 * sin(u * 2.7 + 1.3))
			var ly := top + 10.0 + (ground_y - top - 12.0) * hash01(idx, 9)
			ci.draw_line(Vector2(lx, ly), Vector2(lx - 8.0, ly + 14.0), col.lightened(0.18), 1.5, true)


static func _deco(ci: CanvasItem, pal: Dictionary, scroll: float, w: float, ground_y: float, t: float) -> void:
	var kind: String = pal["deco_kind"]
	var col: Color = pal["deco"]
	var f := 0.5
	var slot := 120.0
	match kind:
		Chapters.DECO_BAMBOO:
			slot = 150.0
		Chapters.DECO_ROOTS:
			slot = 190.0
		Chapters.DECO_LOTUS:
			slot = 130.0
	var off := scroll * f
	var i0 := int(floor(off / slot))
	for k in int(w / slot) + 3:
		var idx := i0 + k
		var x := idx * slot - off + hash01(idx, 5) * 40.0
		match kind:
			Chapters.DECO_GRASS, Chapters.DECO_FIREFLY:
				for b in 4:
					var bx := x + b * 9.0
					var bh := 40.0 + 44.0 * hash01(idx * 7 + b, 2)
					var lean := (hash01(idx * 7 + b, 3) - 0.5) * 30.0 + sin(t * 1.5 + idx + b) * 4.0
					ci.draw_colored_polygon(PackedVector2Array([Vector2(bx - 5.0, ground_y), Vector2(bx + lean, ground_y - bh), Vector2(bx + 5.0, ground_y)]), col)
				if hash01(idx, 11) > 0.6:
					ci.draw_circle(Vector2(x + 14.0, ground_y - 28.0), 5.0, Color("f8e26a") if hash01(idx, 12) > 0.5 else Color("f19ac2"))
				if kind == Chapters.DECO_FIREFLY:
					var fy := ground_y - 70.0 - 60.0 * hash01(idx, 13) + sin(t * 2.0 + idx) * 12.0
					ci.draw_circle(Vector2(x + 30.0, fy), 9.0, Color(1.0, 0.95, 0.5, 0.18))
					ci.draw_circle(Vector2(x + 30.0, fy), 3.0, Color(1.0, 0.97, 0.6, 0.95))
			Chapters.DECO_LOTUS:
				var sh := 46.0 + 40.0 * hash01(idx, 2)
				ci.draw_line(Vector2(x, ground_y), Vector2(x + 4.0, ground_y - sh), col, 3.0, true)
				ellipse(ci, Vector2(x + 4.0, ground_y - sh), 40.0, 9.0, col.lightened(0.1), 0.0, 18)
				ellipse(ci, Vector2(x + 4.0, ground_y - sh - 2.0), 32.0, 5.0, col.lightened(0.25), 0.0, 18)
				if hash01(idx, 6) > 0.55:
					for p in 5:
						ellipse(ci, Vector2(x + 4.0, ground_y - sh - 14.0) + Vector2.from_angle(-PI * 0.5 + (p - 2) * 0.45) * 8.0, 4.0, 11.0, Color("f7a9c4"), (p - 2) * 0.45, 8)
			Chapters.DECO_BAMBOO:
				var bw := 16.0
				ci.draw_rect(Rect2(x, 0.0, bw, ground_y), col)
				ci.draw_rect(Rect2(x, 0.0, 4.0, ground_y), col.lightened(0.18))
				var ny := fposmod(ground_y, 74.0)
				while ny < ground_y:
					ci.draw_rect(Rect2(x - 2.0, ny, bw + 4.0, 5.0), col.darkened(0.25))
					ny += 74.0
				for lf in 3:
					var ly := 40.0 + lf * 90.0 + 30.0 * hash01(idx, lf)
					ci.draw_colored_polygon(PackedVector2Array([Vector2(x + bw, ly), Vector2(x + 58.0, ly - 10.0 + sin(t + idx) * 3.0), Vector2(x + bw, ly + 8.0)]), col.lightened(0.1))
			Chapters.DECO_ROOTS:
				# Rễ buông từ trần và đèn vàng treo lơ lửng.
				var rl := 70.0 + 120.0 * hash01(idx, 2)
				taper(ci, PackedVector2Array([Vector2(x, -10.0), Vector2(x + 14.0, rl * 0.4), Vector2(x - 6.0, rl * 0.75), Vector2(x + 6.0, rl)]), 11.0, 2.0, Color("4a2c12"))
				if hash01(idx, 8) > 0.45:
					var ly := rl + 14.0
					var lx := x + 6.0
					var fl := 0.85 + 0.15 * sin(t * 9.0 + idx * 3.0)
					for g in 4:
						ci.draw_circle(Vector2(lx, ly), (62.0 - g * 13.0) * fl, Color(col, 0.07 + g * 0.05))
					ci.draw_circle(Vector2(lx, ly), 8.0, Color("fff0b8"))
					ci.draw_arc(Vector2(lx, ly), 9.5, 0.0, TAU, 14, Color("5a3411"), 2.2, true)


# ---------------------------------------------------------------- hiệu ứng hạt

static func particles(ci: CanvasItem, list: Array[Dictionary]) -> void:
	for p in list:
		var life: float = p["life"]
		var max_life: float = p["max"]
		var k := clampf(life / max_life, 0.0, 1.0)
		var col: Color = p["color"]
		ci.draw_circle(p["pos"], float(p["size"]) * (0.4 + 0.6 * k), Color(col, col.a * k))
