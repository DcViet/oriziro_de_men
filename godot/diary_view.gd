class_name DiaryView
## Khung "nhật ký của Dế Mèn" dùng chung: màn mở đầu (trang hẹp) và cuốn sổ trong làng (trang rộng, có tab).
## Giấy, gáy lò xo, băng dính, tab đều là hình TẠM vẽ bằng code đến khi họa sĩ giao bộ giao diện thật.
## Tọa độ hệ 1280 x 720 như làng.

const W := 1280.0
const H := 720.0
## Chữ viết tay của nhật ký (Patrick Hand, giấy phép OFL, có đủ dấu tiếng Việt).
static var hand: Font = preload("res://ui/PatrickHand-Regular.ttf")
## Chữ tiêu đề game (Barriecito) và chữ tiêu đề trang, nút bấm (Bangers); cả hai giấy phép OFL, đủ dấu tiếng Việt.
static var display: Font = preload("res://ui/Barriecito-Regular.ttf")
static var head: Font = preload("res://ui/Bangers-Regular.ttf")
const INK := Color("4a2f17")
const PAPER := Color("f7e9c6")
const PAPER_LINE := Color("e2cf9f")
const ORANGE := Color("bb471c")
const GOLD := Color("e7b762")
const TAB_IDLE := Color("dcc38e")


## Chữ canh giữa theo `c`, có viền tối cho dễ đọc trên ảnh.
static func shadow_text(ci: CanvasItem, f: Font, s: String, c: Vector2, size: int, col: Color = Color("fff1ca"), outline: int = 8) -> void:
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var p := Vector2(c.x - w * 0.5, c.y + (f.get_ascent(size) - f.get_descent(size)) * 0.5)
	ci.draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, Color(0.12, 0.07, 0.03, 0.85))
	ci.draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


## Chữ mực nâu canh giữa theo `c` (mặc định chữ viết tay).
static func ink(ci: CanvasItem, s: String, c: Vector2, size: int, col: Color = INK, f: Font = null) -> void:
	var ft: Font = f if f != null else hand
	var w := ft.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	ci.draw_string(ft, Vector2(c.x - w * 0.5, c.y + (ft.get_ascent(size) - ft.get_descent(size)) * 0.5), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


## Chữ mực nâu canh trái: `p` là điểm giữa-trái của dòng.
static func ink_left(ci: CanvasItem, s: String, p: Vector2, size: int, col: Color = INK, f: Font = null) -> void:
	var ft: Font = f if f != null else hand
	ci.draw_string(ft, Vector2(p.x, p.y + (ft.get_ascent(size) - ft.get_descent(size)) * 0.5), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


## Nút viên thuốc trên giấy; `primary` là nút chính màu cam (mỗi trang chỉ một).
static func row(ci: CanvasItem, hits: Array, held: bool, id: String, r: Rect2, label: String, primary: bool, icon: String = "", size: int = 38) -> void:
	var rr := r.grow(-3.0) if held else r
	Kit.button(ci, rr, primary)
	var col := Kit.label_color(primary)
	if icon != "":
		VillageView.ico(ci, icon, Vector2(rr.position.x + 46.0, rr.get_center().y), 46.0)
	ink(ci, label, rr.get_center() + Vector2(18.0 if icon != "" else 0.0, -2.0), size, col, head)
	hits.append({"rect": r, "id": id})


## Trang sổ từ cột `x` sang phải: khung giấy nhật ký của họa sĩ (panels/journal_page, nơ vàng bốn góc), hơi cách mép màn hình để trang
## nổi lên khỏi nền. `w` là bề ngang trang khi mở xong (giữ để nơi gọi không phải đổi).
static func paper(ci: CanvasItem, x: float, w: float, inset: float = 4.0) -> void:
	# bóng đổ sang trái cho trang nổi lên khỏi nền
	for k in 6:
		ci.draw_rect(Rect2(x - 8.0 - k * 7.0, 0, 8.0 + k * 7.0, H), Color(0.05, 0.03, 0.01, 0.07))
	Kit.panel(ci, Rect2(x, inset, W - x - inset, H - inset * 2.0), "journal_page")


## Một tab dán ở mép trên trang. Tab đang mở liền với giấy và nhô cao hơn.
static func tab(ci: CanvasItem, hits: Array, held: bool, id: String, r: Rect2, label: String, active: bool, icon: String = "") -> void:
	# Tab đang mở là tấm vàng, tab còn lại là tấm xanh rêu; đang giữ thì nhỏ lại một chút.
	var rr := r
	Kit.button(ci, rr, active, held and not active)
	var dy := -2.0
	if icon != "":
		# Icon của họa sĩ nằm bên trái chữ; cả cụm giữ giữa tab.
		var tw := head.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
		var isz := 40.0
		var x0 := rr.get_center().x - (isz + 6.0 + tw) * 0.5
		VillageView.ico_kit(ci, icon, Vector2(x0 + isz * 0.5, rr.get_center().y + dy), isz, Color.WHITE if active else Color(1, 1, 1, 0.78))
		ink(ci, label, Vector2(x0 + isz + 6.0 + tw * 0.5, rr.get_center().y + dy), 30, Kit.label_color(active), head)
	else:
		ink(ci, label, rr.get_center() + Vector2(0, dy), 30, Kit.label_color(active), head)
	if not active:
		hits.append({"rect": r.grow_individual(0, 6, 0, 6), "id": id})


## Nút đóng tròn có dấu ✕ (vẽ bằng nét để không phụ thuộc phông).
static func close_x(ci: CanvasItem, hits: Array, held: bool, c: Vector2) -> void:
	VillageView.kit_button(ci, "close", c, 100.0 * (0.91 if held else 1.0))
	hits.append({"rect": Rect2(c - Vector2(34, 34), Vector2(68, 68)), "id": "close"})
