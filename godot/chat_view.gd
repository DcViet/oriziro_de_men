class_name ChatView
## Vẽ lời NPC nói ngắn trên bản đồ: bong bóng lời thoại trên đầu người nói, các nút chọn nhỏ nằm ngay trên đầu, dưới bong bóng.

## Đang có lời trên bản đồ (main đặt mỗi khung): các màn ẩn dấu chấm than và khung gợi ý bàn tay để khỏi chồng lên.
static var active := false
const CHIP_H := 56.0
const GAP := 14.0


## head: chỗ đỉnh đầu người nói (hệ 1280 x 720). hits nhận c0..c2.
static func draw(ci: CanvasItem, font: Font, c: ChatSim, head: Vector2, hits: Array) -> void:
	if not c.is_open():
		return
	var cs := c.choices()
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
	var cy := head.y - 14.0 - CHIP_H * 0.5 - (1.0 - k) * 14.0
	var xx := x0
	for i in cs.size():
		DuelView._btn(ci, font, hits, "c%d" % i, Lang.t(String(cs[i][0])), xx + ws[i] * 0.5, cy, ws[i], i == 0)
		xx += ws[i] + GAP
	# Bong bóng lời thoại: thẻ giấy kem gọn, ngay trên hàng nút, mũi nhọn chỉ xuống đầu người nói.
	var fs := 21
	var bw := 330.0
	var inner := bw - 56.0
	var sz := font.get_multiline_string_size(c.say(), HORIZONTAL_ALIGNMENT_LEFT, inner, fs)
	var bh := sz.y + 38.0
	var bx := clampf(head.x - bw * 0.5, 14.0, 1280.0 - 14.0 - bw)
	var by := maxf(cy - CHIP_H * 0.5 - 12.0 - bh, 88.0)
	var r := Rect2(bx, by, bw, bh)
	Kit.plate(ci, r, k)
	ci.draw_multiline_string(font, Vector2(bx + 28.0, by + (bh - sz.y) * 0.5 + font.get_ascent(fs)), c.say(), HORIZONTAL_ALIGNMENT_LEFT, inner, fs, 4, Color(0.42, 0.25, 0.11, k))
	Kit.on_button = false
