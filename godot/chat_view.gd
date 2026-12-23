class_name ChatView
## Vẽ lời NPC nói ngắn trên bản đồ: bong bóng lời thoại trên đầu người nói, các nút chọn nhỏ nằm ngay trên đầu, dưới bong bóng.

## Đang có lời trên bản đồ (main đặt mỗi khung): các màn ẩn dấu chấm than và khung gợi ý bàn tay để khỏi chồng lên.
static var active := false
const CHIP_H := 56.0
const GAP := 14.0
## Mép trên thấp nhất của bong bóng (chừa thanh trên cùng của màn chơi) và khe giữa bong bóng với hàng nút.
const TOP := 88.0
const BUBBLE_GAP := 12.0


## Xếp dọc bong bóng (cao bh) và hàng nút quanh đỉnh đầu người nói: trả về (mép trên bong bóng, tâm hàng nút).
## Bình thường hàng nút nằm ngay trên đầu, bong bóng nằm trên hàng nút. Người nói đứng cao hoặc lời dài thì
## bong bóng chạm mép trên: khi đó đẩy hàng nút xuống dưới bong bóng, để bong bóng không bao giờ đè lên nút chọn.
static func place(head_y: float, bh: float) -> Vector2:
	var cy := head_y - 14.0 - CHIP_H * 0.5
	var by := maxf(cy - CHIP_H * 0.5 - BUBBLE_GAP - bh, TOP)
	cy = maxf(cy, by + bh + BUBBLE_GAP + CHIP_H * 0.5)
	return Vector2(by, cy)


## head: chỗ đỉnh đầu người nói (hệ 1280 x 720). hits nhận c0..c2.
static func draw(ci: CanvasItem, font: Font, c: ChatSim, head: Vector2, hits: Array) -> void:
	if not c.is_open():
		return
	var cs := c.choices()
	# Chạm ra ngoài (chỗ trống) là huỷ lời, không chọn gì; nút chọn và dấu ✕ nằm trên nên được ưu tiên.
	hits.append({"id": "close", "rect": Rect2(0, 0, 1280, 720)})
	var k := clampf(c.t / 0.18, 0.0, 1.0)
	k = 1.0 - (1.0 - k) * (1.0 - k)
	var fo := DuelView._font(font)
	# Bề rộng từng nút theo chữ, rồi xếp hàng ngang giữa đầu người nói (kẹp trong màn hình).
	var ws: Array[float] = []
	var total := 0.0
	for ch in cs:
		var w := clampf(fo.get_string_size(Lang.t(String(ch[0])), HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 48.0, 120.0, 330.0)
		ws.append(w)
		total += w
	total += GAP * maxf(0.0, cs.size() - 1)
	var x0 := clampf(head.x - total * 0.5, 14.0, 1280.0 - 14.0 - total)
	# Đo bong bóng trước để biết hàng nút đặt ở đâu (xem place).
	var fs := 21
	var bw := 400.0
	var inner := bw - 56.0
	var sz := font.get_multiline_string_size(c.say(), HORIZONTAL_ALIGNMENT_LEFT, inner, fs)
	var bh := sz.y + 38.0
	var pos := place(head.y, bh)
	var lift := (1.0 - k) * 14.0
	var cy := pos.y - lift
	var xx := x0
	for i in cs.size():
		DuelView._btn(ci, font, hits, "c%d" % i, Lang.t(String(cs[i][0])), xx + ws[i] * 0.5, cy, ws[i], i == 0)
		xx += ws[i] + GAP
	# Bong bóng lời thoại: thẻ giấy kem gọn, ngay trên hàng nút. Không giới hạn số dòng: lời dài thì thẻ cao lên, không cắt chữ.
	var bx := clampf(head.x - bw * 0.5, 14.0, 1280.0 - 14.0 - bw)
	var by := pos.x - lift
	var r := Rect2(bx, by, bw, bh)
	Kit.plate(ci, r, k)
	ci.draw_multiline_string(font, Vector2(bx + 28.0, by + (bh - sz.y) * 0.5 + font.get_ascent(fs)), c.say(), HORIZONTAL_ALIGNMENT_LEFT, inner, fs, -1, Color(0.42, 0.25, 0.11, k))
	Kit.on_button = false
	# Nút ✕ ở góc bong bóng: huỷ lời (cùng việc với Esc hay chạm ra ngoài).
	var xc := Vector2(r.end.x - 4.0, r.position.y + 4.0)
	VillageView.kit_button(ci, "close", xc, 62.0, k)
	hits.append({"id": "close", "rect": Rect2(xc - Vector2(40, 40), Vector2(80, 80))})
