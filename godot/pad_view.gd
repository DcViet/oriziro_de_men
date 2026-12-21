class_name PadView
extends RefCounted
## Bộ nút điều khiển chung cho mọi bản đồ 2D (hang, đồi cỏ, chợ, lối về, cánh đồng, đường chạy): mỗi nút một chỗ, một cỡ,
## một kiểu nhấn, màn nào cũng dùng lại để người chơi không phải làm quen lại. Màn chỉ chọn nút nào cần hiện.
##   trái, phải, ngồi (cụm trái) · bàn tay, nhảy (cụm phải) · tạm dừng (góc trên phải).

## Chỗ và cỡ ô của từng nút (hệ 1280 x 720).
const AT := {
	"left": Vector2(79, 638), "right": Vector2(213, 638), "down": Vector2(337, 638),
	"hand": Vector2(1062, 638), "up": Vector2(1213, 638), "pause": Vector2(1235.5, 50.5),
}
const CELL := {"left": 146.0, "right": 146.0, "down": 111.0, "hand": 150.0, "up": 150.0, "pause": 70.0}
## Nút nhấn xuống thì nhỏ lại một chút.
const PRESS := 0.95
const RING := Color("ffda46")


## Chỉ vẽ nút (màn tự lo vùng chạm riêng, như đường chạy chạm cả nửa màn hình).
static func draw(ci: CanvasItem, id: String, pressed: bool = false, a: float = 1.0) -> void:
	var cell: float = CELL[id]
	VillageView.kit_button(ci, id, AT[id], cell * (PRESS if pressed else 1.0), a, pressed)


## Vẽ nút `id` vào chỗ của nút `slot` (màn chạy không có mũi tên trái phải nên nút cúi đứng ở chỗ ngón cái trái, ngay dưới ngón).
static func draw_in(ci: CanvasItem, id: String, slot: String, pressed: bool = false) -> void:
	var cell: float = CELL[slot]
	VillageView.kit_button(ci, id, AT[slot], cell * (PRESS if pressed else 1.0), 1.0, pressed)


## Vùng chạm vuông quanh nút.
static func rect(id: String) -> Rect2:
	var cell: float = CELL[id]
	return Rect2((AT[id] as Vector2) - Vector2(cell, cell) * 0.5, Vector2(cell, cell))


## Vẽ nút và thêm vùng chạm cùng tên.
static func button(ci: CanvasItem, hits: Array, held: Dictionary, id: String) -> void:
	var down: bool = held.get(id, false)
	draw(ci, id, down)
	hits.append({"rect": rect(id), "id": id})


## Nút bàn tay: có thứ để bấm (near) thì sáng và có viền vàng, không có thì mờ. `hit_id` là lệnh gửi về màn chơi.
static func hand(ci: CanvasItem, hits: Array, held: Dictionary, hit_id: String, near: bool) -> void:
	draw(ci, "hand", held.get(hit_id, false), 1.0 if near else 0.45)
	if near:
		ci.draw_arc(AT["hand"], float(CELL["hand"]) * 0.43, 0.0, TAU, 48, RING, 4.0, true)
	hits.append({"rect": rect("hand"), "id": hit_id})
