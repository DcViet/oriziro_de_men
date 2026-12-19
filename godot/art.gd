class_name Art
## Đồ họa vẽ bằng code (không dùng ảnh): hàm vẽ dùng chung (elip, sao, đường cong...) và Dế Mèn theo khung hình.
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


# ---------------------------------------------------------------- vật cản và nhặt

# ---------------------------------------------------------------- phông nền phần chạy

# ---------------------------------------------------------------- hiệu ứng hạt
