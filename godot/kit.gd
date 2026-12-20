class_name Kit
## Khung, tấm nền và nút của họa sĩ (art/kit) dùng chung cho mọi màn, thay cho hộp bo góc vẽ bằng code.
## Mọi khung đều là ảnh kéo giãn kiểu 9 phần: bốn góc giữ nguyên tỉ lệ, cạnh và ruột kéo theo ô đặt.
## Nơi gọi chọn loại khung theo việc (bảng tên, nhãn, nút, bảng lớn), hộp cũ (DuelView._rect, VillageView._box) cũng đi qua đây.

## Lề cắt 9 phần theo điểm ảnh nguồn (trái, trên, phải, dưới) và kích thước ảnh, lấy từ manifest.json của kit V3.
const SLICE := {
	"panels/inventory": [50, 42, 50, 42, 661, 285],
	"panels/hud": [50, 42, 50, 42, 666, 249],
	"panels/dialogue": [50, 42, 50, 42, 668, 270],
	"panels/journal_page": [50, 42, 50, 42, 660, 285],
	"panels/reward": [50, 42, 50, 42, 671, 274],
	"panels/defeat": [50, 42, 50, 42, 672, 269],
	"plates/title": [82, 60, 82, 60, 523, 164],
	"plates/paper": [60, 50, 60, 50, 523, 163],
	"plates/primary": [70, 60, 70, 60, 578, 243],
	"plates/selected": [70, 50, 70, 50, 496, 167],
	"plates/secondary": [70, 50, 70, 50, 494, 167],
	"plates/resource": [60, 40, 60, 40, 559, 99],
}
## Tỉ lệ vẽ lề của khung lớn so với ảnh nguồn (ảnh nguồn rộng 660 điểm, cao hơn thiết kế 1280 x 720 nhiều).
const PANEL_K := 0.7

const WARM := Color(1.0, 0.5, 0.38)

## Biển gỗ (signs/): mỗi kiểu là [lề cắt 9 phần trái và phải, cao ảnh nguồn, ô chữ x, y, rộng, cao] theo ảnh nguồn rộng 512 (manifest.json của bộ UI màu nước).
## Ổ khóa nằm ở đuôi biển nên bản _locked chừa lề phải rộng hơn.
const SIGNS := {
	"wood": [70, 70, 160, 52, 28, 408, 100],
	"wood_locked": [70, 140, 160, 52, 28, 320, 100],
	"post": [70, 70, 230, 54, 17, 404, 116],
	"post_locked": [70, 146, 230, 54, 17, 312, 116],
	"entrance": [70, 70, 212, 59, 22, 394, 90],
	"left": [116, 60, 160, 116, 28, 344, 100],
	"left_locked": [116, 144, 160, 116, 28, 252, 100],
	"right": [60, 116, 160, 52, 28, 344, 100],
	"right_locked": [60, 208, 160, 52, 28, 252, 100],
}
const SIGN_INK := Color("502b16")


## Biển gỗ rộng vừa chữ, cao `h` (cao ảnh nguồn nhân tỉ lệ), tâm `c`. `kind`: wood, post (có cọc), entrance (mũi tên xuống), left, right; `locked` thêm ổ khóa.
## Trả về ô đã vẽ để đặt vùng chạm.
static func sign(ci: CanvasItem, font: Font, kind: String, label: String, c: Vector2, h: float, locked: bool = false, size: int = 20) -> Rect2:
	var key := kind + ("_locked" if locked and kind != "entrance" else "")
	var sp: Array = SIGNS[key]
	var sh := float(sp[2])
	var k := h / sh
	var ml := float(sp[3])
	var mr := 512.0 - float(sp[3]) - float(sp[5])
	var tw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var w := tw + (ml + mr) * k + 12.0
	var r := Rect2(c - Vector2(w, h) * 0.5, Vector2(w, h))
	_nine(ci, "signs/" + key, [sp[0], 40, sp[1], 40, 512, sh], r, k)
	var tcx := r.position.x + (ml + (w / k - ml - mr) * 0.5) * k
	var tcy := r.position.y + (float(sp[4]) + float(sp[6]) * 0.5) * k
	var base := tcy + (font.get_ascent(size) - font.get_descent(size)) * 0.5
	ci.draw_string(font, Vector2(tcx - tw * 0.5, base), label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, SIGN_INK)
	return r


## Vẽ `name` kéo giãn 9 phần vào `r`; `k` là tỉ lệ vẽ lề (nhỏ lại nếu ô đặt quá bé). `mod` là màu nhân.
static func nine(ci: CanvasItem, name: String, r: Rect2, k: float, mod: Color = Color.WHITE) -> void:
	_nine(ci, name, SLICE[name], r, k, mod)


static func _nine(ci: CanvasItem, name: String, sl: Array, r: Rect2, k: float, mod: Color = Color.WHITE) -> void:
	var t := VillageView.kit(name)
	var l := float(sl[0]) * k
	var u := float(sl[1]) * k
	var rt := float(sl[2]) * k
	var d := float(sl[3]) * k
	var fit := minf(1.0, minf(r.size.x / (l + rt + 2.0), r.size.y / (u + d + 2.0)))
	l *= fit
	u *= fit
	rt *= fit
	d *= fit
	var sw := float(sl[4])
	var sh := float(sl[5])
	var xs := [r.position.x, r.position.x + l, r.end.x - rt, r.end.x]
	var ys := [r.position.y, r.position.y + u, r.end.y - d, r.end.y]
	var sx := [0.0, float(sl[0]), sw - float(sl[2]), sw]
	var sy := [0.0, float(sl[1]), sh - float(sl[3]), sh]
	for j in 3:
		for i in 3:
			ci.draw_texture_rect_region(t, Rect2(xs[i], ys[j], xs[i + 1] - xs[i], ys[j + 1] - ys[j]), Rect2(sx[i], sy[j], sx[i + 1] - sx[i], sy[j + 1] - sy[j]), mod)


## Bảng lớn (hộp thoại, màn kết quả): mood là inventory (xanh rêu, chữ sáng), journal_page (giấy), reward (giấy, thắng) hoặc defeat (đỏ, thua).
## Bộ UI màu nước: "inventory" dùng tấm xanh rêu panels/hud để chữ kem cũ vẫn đọc được.
static func panel(ci: CanvasItem, r: Rect2, mood: String = "inventory", a: float = 1.0) -> void:
	light = mood in ["paper", "journal_page"]
	on_button = false
	nine(ci, "panels/hud" if mood == "inventory" else ("panels/journal_page" if mood == "paper" else "panels/" + mood), r, PANEL_K, Color(1, 1, 1, a))


## Bảng tên, nhãn, dòng chú thích: nền xanh rêu (cảnh báo là mảng đỏ). Lề tỉ lệ theo chiều cao ô.
static func plate(ci: CanvasItem, r: Rect2, a: float = 1.0, warm: bool = false) -> void:
	var k := clampf(r.size.y / 160.0, 0.18, 0.5)
	light = not warm
	on_button = false
	if warm:
		nine(ci, "plates/primary", r, k, Color(1, 1, 1, a))
	else:
		# Giấy xé kem (như thẻ cấp, thẻ tên phòng ở làng), chữ mực nâu.
		nine(ci, "plates/paper", r, k, Color(1, 1, 1, a))


## Nút chữ: xanh rêu thường, vàng khi là nút chính (`hot`). `down` là đang giữ (nhỏ lại một chút).
static func button(ci: CanvasItem, r: Rect2, hot: bool, down: bool = false) -> void:
	var rr := r.grow(-r.size.y * 0.04) if down else r
	var k := clampf(rr.size.y / 160.0, 0.2, 0.5)
	light = false
	on_button = true
	nine(ci, "plates/selected" if hot else "plates/secondary", rr, k)


## Chữ trên nút: nút vàng dùng mực nâu, nút xanh rêu dùng kem (màu của kit).
static func label_color(hot: bool) -> Color:
	return Color("4a2a0c") if hot else Color("fff0c7")


## Hộp cũ (nền `fill`, viền `line`) đổi sang khung của họa sĩ theo màu và cỡ: đỏ là nhãn cảnh báo, ô lớn là bảng, còn lại là bảng tên.
static func frame(ci: CanvasItem, r: Rect2, fill: Color, a: float = 1.0) -> void:
	var red := fill.r > fill.g + 0.22 and fill.r > fill.b + 0.22
	if r.size.y >= 150.0 and r.size.x >= 440.0:
		panel(ci, r, "defeat" if red else "paper", a)
	else:
		plate(ci, r, a, red)


## Đang vẽ chữ trên bảng vàng (màn thắng): chữ kem, vàng nhạt đổi sang mực nâu cho đọc được. Bật quanh đoạn vẽ bảng thưởng.
static var on_gold := false
## Vừa vẽ tấm nền sáng (giấy kem, bảng vàng): chữ vẽ ngay sau đó phải là mực nâu. Mỗi tấm nền, nút vẽ sau sẽ đặt lại cờ này.
static var light := false
## Vừa vẽ nút chữ: nhãn nút đã có màu riêng (label_color), không đổi mực.
static var on_button := false


static func ink(col: Color) -> Color:
	if on_button:
		return col
	if not on_gold:
		if light and col.get_luminance() > 0.5:
			# Chữ sáng (kem, vàng, xanh nhạt) đổi sang mực nâu; màu có sắc thì chỉ tối lại.
			if col.s < 0.3:
				return Color("4a2a0c")
			return col.darkened(0.55)
		return col
	if col == DuelView.IVORY:
		return Color("4a2a0c")
	if col == DuelView.GOLD:
		return Color("8a3a0c")
	if col == DuelView.RED:
		return Color("8f1f10")
	if col == DuelView.MINT:
		return Color("1c5a36")
	if col.get_luminance() > 0.6:
		return col.darkened(0.55) if col.s >= 0.3 else Color("4a2a0c")
	return col
