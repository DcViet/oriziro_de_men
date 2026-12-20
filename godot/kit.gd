class_name Kit
## Khung, tấm nền và nút của họa sĩ (art/kit) dùng chung cho mọi màn, thay cho hộp bo góc vẽ bằng code.
## Mọi khung đều là ảnh kéo giãn kiểu 9 phần: bốn góc giữ nguyên tỉ lệ, cạnh và ruột kéo theo ô đặt.
## Nơi gọi chọn loại khung theo việc (bảng tên, nhãn, nút, bảng lớn), hộp cũ (DuelView._rect, VillageView._box) cũng đi qua đây.

## Lề cắt 9 phần theo điểm ảnh nguồn (trái, trên, phải, dưới) và kích thước ảnh, lấy từ manifest.json của kit V3.
const SLICE := {
	"panels/inventory": [106, 96, 106, 96, 661, 285],
	"panels/journal_page": [112, 106, 112, 106, 660, 285],
	"panels/reward": [270, 136, 270, 56, 671, 274],
	"panels/defeat": [250, 140, 250, 56, 672, 269],
	"plates/title": [52, 40, 90, 40, 520, 160],
	"plates/paper": [52, 40, 90, 40, 520, 160],
	"plates/selected": [70, 50, 70, 50, 500, 160],
	"plates/secondary": [70, 50, 70, 50, 500, 160],
}
## Tỉ lệ vẽ lề của khung lớn so với ảnh nguồn (ảnh nguồn rộng 660 điểm, cao hơn thiết kế 1280 x 720 nhiều).
const PANEL_K := 0.5

const WARM := Color(1.0, 0.5, 0.38)


## Vẽ `name` kéo giãn 9 phần vào `r`; `k` là tỉ lệ vẽ lề (nhỏ lại nếu ô đặt quá bé). `mod` là màu nhân.
static func nine(ci: CanvasItem, name: String, r: Rect2, k: float, mod: Color = Color.WHITE) -> void:
	var sl: Array = SLICE[name]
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


## Bảng lớn (hộp thoại, màn kết quả): mood là inventory (xanh), journal_page (giấy), reward (vàng, thắng) hoặc defeat (đỏ, thua).
static func panel(ci: CanvasItem, r: Rect2, mood: String = "inventory", a: float = 1.0) -> void:
	nine(ci, "panels/" + mood, r, PANEL_K, Color(1, 1, 1, a))


## Bảng tên, nhãn, dòng chú thích: nền xanh bảng đen viền vàng. Lề tỉ lệ theo chiều cao ô.
static func plate(ci: CanvasItem, r: Rect2, a: float = 1.0, warm: bool = false) -> void:
	var k := clampf(r.size.y / 160.0, 0.18, 0.5)
	if warm:
		nine(ci, "plates/selected", r, k, Color(WARM, a))
	else:
		nine(ci, "plates/title", r, k, Color(1, 1, 1, a))


## Nút chữ: xanh rêu thường, vàng khi là nút chính (`hot`). `down` là đang giữ (nhỏ lại một chút).
static func button(ci: CanvasItem, r: Rect2, hot: bool, down: bool = false) -> void:
	var rr := r.grow(-r.size.y * 0.04) if down else r
	var k := clampf(rr.size.y / 160.0, 0.2, 0.5)
	nine(ci, "plates/selected" if hot else "plates/secondary", rr, k)


## Chữ trên nút: nút vàng dùng mực nâu, nút xanh rêu dùng kem (màu của kit).
static func label_color(hot: bool) -> Color:
	return Color("4a2a0c") if hot else Color("fff0c7")


## Hộp cũ (nền `fill`, viền `line`) đổi sang khung của họa sĩ theo màu và cỡ: đỏ là nhãn cảnh báo, ô lớn là bảng, còn lại là bảng tên.
static func frame(ci: CanvasItem, r: Rect2, fill: Color, a: float = 1.0) -> void:
	var red := fill.r > fill.g + 0.22 and fill.r > fill.b + 0.22
	if r.size.y >= 150.0 and r.size.x >= 440.0:
		panel(ci, r, "defeat" if red else "inventory", a)
	else:
		plate(ci, r, a, red)


## Đang vẽ chữ trên bảng vàng (màn thắng): chữ kem, vàng nhạt đổi sang mực nâu cho đọc được. Bật quanh đoạn vẽ bảng thưởng.
static var on_gold := false


static func ink(col: Color) -> Color:
	if not on_gold:
		return col
	if col == DuelView.IVORY:
		return Color("4a2a0c")
	if col == DuelView.GOLD:
		return Color("8a3a0c")
	if col == DuelView.RED:
		return Color("8f1f10")
	if col == DuelView.MINT:
		return Color("1c5a36")
	return col
