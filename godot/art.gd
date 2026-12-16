class_name Art
## Đồ họa vẽ bằng code (không dùng ảnh): hàm vẽ dùng chung, Dế Mèn, Chị Cốc,
## vật cản và phông nền của phần chạy. Bản đồ nằm ở map_art.gd.
## Mọi hàm gọi `ci.draw_*`, nên chỉ dùng được trong _draw của một CanvasItem.

const OUTLINE := Color("2b1608")

## Phép biến đổi nền của lớp đang vẽ (ví dụ bản đồ thu phóng, rung màn hình).
## Hàm vẽ nhân vật nhân thêm vào đây thay vì ghi đè.
static var base_xf := Transform2D.IDENTITY

# ---------------------------------------------------------------- ảnh sprite (res://art/, quy ước ở sprite_spec.gd)
const TEX_DIR := "res://art/"
static var _tex: Dictionary = {}


static func tex(name: String) -> Texture2D:
	if not _tex.has(name):
		_tex[name] = load(TEX_DIR + name + ".png")
	return _tex[name]


## Vẽ sprite theo hợp đồng trong SpriteSpec: co theo chiều rộng thế giới, giữ tỉ lệ ảnh,
## đặt điểm neo tại pos. flip lật ngang quanh điểm neo; mul phóng to thêm (nhân vật theo scale_f).
static func sprite(ci: CanvasItem, name: String, pos: Vector2, flip: bool = false, mod: Color = Color.WHITE, squash: Vector2 = Vector2.ONE, mul: float = 1.0) -> void:
	var t := tex(name)
	var sp: Dictionary = SpriteSpec.spec_of(name)
	var w: float = float(sp["w"]) * mul
	var size := Vector2(w, w * float(t.get_height()) / float(t.get_width()))
	var anchor := Vector2(float(sp["ax"]), float(sp["ay"])) * size
	var fx := (-1.0 if flip else 1.0) * squash.x
	ci.draw_set_transform_matrix(base_xf * Transform2D(Vector2(fx, 0.0), Vector2(0.0, squash.y), pos))
	ci.draw_texture_rect(t, Rect2(-anchor, size), false, mod)
	ci.draw_set_transform_matrix(base_xf)


## Bóng đổ mềm dưới chân.
static func shadow(ci: CanvasItem, c: Vector2, rx: float, ry: float, alpha: float) -> void:
	ci.draw_set_transform_matrix(base_xf)
	ellipse(ci, c, rx, ry, Color(0.17, 0.09, 0.03, alpha * 0.5), 0.0, 20)
	ellipse(ci, c, rx * 0.72, ry * 0.7, Color(0.17, 0.09, 0.03, alpha * 0.7), 0.0, 20)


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


## Khung hình của một hoạt ảnh Dế Mèn sau `secs` giây kể từ lúc bắt đầu; speed > 1 phát nhanh hơn.
static func demen_frame(anim: String, secs: float, speed: float = 1.0) -> int:
	var info: Dictionary = SpriteSpec.DEMEN_ANIMS[anim]
	var ms: Array = info["ms"]
	var total := 0.0
	for m in ms:
		total += float(m)
	var at := secs * 1000.0 * speed
	if info["loop"]:
		at = fposmod(at, total)
	var acc := 0.0
	for i in ms.size():
		acc += float(ms[i])
		if at < acc:
			return i
	return ms.size() - 1


## Thời gian đã cúi liên tục, để phát tư thế ngồi xuống đúng nhịp.
static var _duck_age := 0.0
static var _prev_t := 0.0


## Dế Mèn quay mặt sang phải. (x, feet_y) là điểm giữa hai chân. t = 0 là đứng chờ.
## vy là vận tốc lên (dương là đang bay lên) để chọn khung nhảy. attack là "punch" hoặc "kick"
## khi đang ra đòn, attack_t là số giây kể từ lúc ra đòn.
static func player(ci: CanvasItem, x: float, feet_y: float, crouch: bool, air: bool, t: float, scale_f: float = 1.0, flip: bool = false, vy: float = 0.0, attack: String = "", attack_t: float = 0.0) -> void:
	var dt := t - _prev_t
	_prev_t = t
	if crouch and not air:
		_duck_age += maxf(dt, 0.0)
	else:
		_duck_age = 0.0
	var frame := ""
	if attack != "":
		# Đòn đánh phát nhanh 1,5 lần để khung ra đòn rơi đúng cửa sổ trúng của sim.
		var an := "%s_right" % attack
		frame = "demen/%s/%02d" % [an, demen_frame(an, attack_t, 1.5)]
	elif air:
		# Khung 00 là lấy đà và khung 05 là tiếp đất; trên không dùng 01 đến 04 theo vận tốc.
		var k := 1 if vy > 350.0 else (2 if vy > 0.0 else (3 if vy > -350.0 else 4))
		frame = "demen/jump_right/%02d" % k
	elif crouch:
		# Ngồi xuống nhanh gấp đôi rồi giữ tư thế thu người (khung 04), chưa ngồi bệt hẳn.
		frame = "demen/sit_right/%02d" % mini(demen_frame("sit_right", _duck_age, 2.0), 4)
	elif t <= 0.0:
		frame = "demen/sit_right/00"
	else:
		frame = "demen/walk_right/%02d" % demen_frame("walk_right", t, 1.35)
	if not air:
		shadow(ci, Vector2(x - 2.0 * scale_f, feet_y + 1.0), 26.0 * scale_f, 4.0 * scale_f, 0.3)
	sprite(ci, frame, Vector2(x, feet_y), flip, Color.WHITE, Vector2.ONE, scale_f)


## Chị Cốc nhìn nghiêng, quay mặt sang phải. (head_x) là tâm đầu.
static func cuoc(ci: CanvasItem, head_x: float, ground_y: float, t: float) -> void:
	var bob := sin(t * 7.0) * 5.0 - 10.0
	shadow(ci, Vector2(head_x - 150.0, ground_y + 2.0), 150.0, 8.0, 0.22)
	var frame := "chars/cuoc_up" if sin(t * 9.0) > 0.0 else "chars/cuoc_down"
	sprite(ci, frame, Vector2(head_x, ground_y + bob))


# ---------------------------------------------------------------- vật cản và nhặt

static func obstacle(ci: CanvasItem, o: Dictionary, sx: float, ground_y: float, t: float, _pal: Dictionary) -> void:
	var w: float = o["w"]
	var kind: int = o["kind"]
	var faded: bool = o["hit"]
	if o.get("smashed", false):
		return
	var a := 0.55 if faded else 1.0
	var mod := Color(1.0, 1.0, 1.0, a)
	var cx := sx + w * 0.5
	match kind:
		Chapters.Kind.ROCK:
			shadow(ci, Vector2(cx, ground_y + 1.0), w * 0.62, 5.0, 0.3 * a)
			sprite(ci, "props/rock", Vector2(cx, ground_y + 1.0), false, mod)
		Chapters.Kind.THORN:
			shadow(ci, Vector2(cx, ground_y + 1.0), w * 0.55, 4.0, 0.3 * a)
			sprite(ci, "props/thorn", Vector2(cx, ground_y + 1.0), false, mod)
		Chapters.Kind.PUDDLE:
			sprite(ci, "props/puddle", Vector2(cx, ground_y + 5.0), false, mod)
			var r := fposmod(t * 0.8, 1.0)
			ci.draw_arc(Vector2(cx + 20.0, ground_y + 5.0), 6.0 + r * 28.0, 0.0, TAU, 24, Color(1, 1, 1, 0.5 * (1.0 - r) * a), 1.6, true)
		Chapters.Kind.DRAGONFLY:
			var cy := ground_y - 62.0 + sin(t * 5.0 + sx * 0.01) * 4.0
			shadow(ci, Vector2(cx, ground_y + 1.0), 30.0, 3.5, 0.16 * a)
			var frame := "props/dragonfly_a" if fposmod(t * 14.0, 1.0) < 0.5 else "props/dragonfly_b"
			sprite(ci, frame, Vector2(cx, cy), true, mod)
		_:
			var wsp: Dictionary = SpriteSpec.SPECS["props/web"]
			var wt := tex("props/web")
			var wh: float = float(wsp["w"]) * float(wt.get_height()) / float(wt.get_width())
			var wy := ground_y - 73.0 + sin(t * 3.0 + sx * 0.02) * 3.0
			var top := wy - float(wsp["ay"]) * wh
			ci.draw_line(Vector2(cx, -10.0), Vector2(cx, top + 2.0), Color(OUTLINE, 0.4 * a), 3.2, true)
			ci.draw_line(Vector2(cx, -10.0), Vector2(cx, top + 2.0), Color(1.0, 1.0, 0.96, 0.95 * a), 1.6, true)
			sprite(ci, "props/web", Vector2(cx, wy), false, mod)


static func dew(ci: CanvasItem, p: Vector2, t: float) -> void:
	var c := p + Vector2(0.0, sin(t * 4.0 + p.x * 0.02) * 2.5)
	sprite(ci, "props/dew", c)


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
