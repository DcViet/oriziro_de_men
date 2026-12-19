class_name Clip
## Hoạt ảnh theo atlas của họa sĩ (gói Men_Animation_V3, clips.json): mỗi ô vuông 512 x 512 xếp theo hàng,
## chân (hoặc mỏ, với chim) đặt ở điểm neo `pivot` của ô. Nhịp chạy, bò, đi nên tính theo quãng đường
## (at_phase), không theo giờ, để chân không trượt; cánh vỗ, ong bay tính theo giờ (at_time).
## Mô phỏng không đụng tới lớp này; chỉ các màn vẽ dùng.

const CELL := 512.0
## cols: số cột của atlas; pivot: điểm neo trong ô; fps: nhịp xem mẫu; seq: thứ tự phát các ô.
const CLIPS := {
	# V4: đứng nghỉ (chu kỳ 5 giây có nhịp nghỉ, ngẩng đầu, chống hông), hạ và đứng lên khi cúi (dip), chạy cúi (low).
	"idle": {"cols": 3, "pivot": Vector2(256, 464), "fps": 6.0, "seq": [0, 0, 1, 2, 2, 1, 0, 0, 1, 2, 3, 4, 4, 3, 2, 1, 0, 0, 1, 2, 3, 4, 5, 5, 5, 5, 4, 3, 2, 1]},
	"low": {"cols": 3, "pivot": Vector2(256, 464), "fps": 18.0, "seq": [0, 1, 4, 5, 3, 2]},
	"dip": {"cols": 2, "pivot": Vector2(256, 464), "fps": 20.0, "seq": [0, 1]},
	"sprint": {"cols": 4, "pivot": Vector2(256, 464), "fps": 16.0, "seq": [0, 1, 2, 3, 4, 5, 6, 7]},
	"wing": {"cols": 3, "pivot": Vector2(498, 256), "fps": 24.0, "seq": [0, 1, 2, 3, 4, 5, 4, 3, 2, 1]},
	"march0": {"cols": 4, "pivot": Vector2(256, 464), "fps": 10.0, "seq": [0, 1, 2, 3]},
	"march1": {"cols": 4, "pivot": Vector2(256, 464), "fps": 10.0, "seq": [0, 1, 2, 3]},
	"march2": {"cols": 4, "pivot": Vector2(256, 464), "fps": 10.0, "seq": [0, 1, 2, 3]},
	"crawl0": {"cols": 4, "pivot": Vector2(256, 464), "fps": 12.0, "seq": [0, 1, 2, 3]},
	"crawl1": {"cols": 4, "pivot": Vector2(256, 464), "fps": 12.0, "seq": [0, 1, 2, 3]},
	"buzz": {"cols": 4, "pivot": Vector2(256, 464), "fps": 30.0, "seq": [0, 1, 2, 3, 2, 1]},
}


## Đứng nghỉ chạy chậm lại cho đỡ rối mắt (họa sĩ sẽ chỉnh lại bộ idle): 1,0 là nhịp gốc 6 ô mỗi giây.
const IDLE_SPEED := 0.5


## Vẽ Dế Mèn đứng nghỉ (idle) tại giờ `t` giây, chậm theo IDLE_SPEED.
static func draw_idle(ci: CanvasItem, tex: Texture2D, at: Vector2, scale: float, t: float, flip: bool = false) -> void:
	draw_pos(ci, tex, "idle", pos_time("idle", t, IDLE_SPEED), at, scale, flip)


## Vị trí liên tục trong chuỗi ô (0 tới số ô) tại thời điểm `t` giây; `speed` < 1 là chậm lại.
static func pos_time(id: String, t: float, speed: float = 1.0) -> float:
	var c: Dictionary = CLIPS[id]
	return fposmod(t * float(c["fps"]) * speed, float((c["seq"] as Array).size()))


## Vị trí liên tục trong chuỗi ô tại pha `phase` (một vòng = 1,0).
static func pos_phase(id: String, phase: float) -> float:
	return fposmod(phase, 1.0) * float((CLIPS[id]["seq"] as Array).size())


## Ô hình tại thời điểm `t` giây.
static func at_time(id: String, t: float) -> int:
	var c: Dictionary = CLIPS[id]
	var seq: Array = c["seq"]
	return int(seq[int(floor(fposmod(t * float(c["fps"]), float(seq.size())))) % seq.size()])


## Ô hình tại pha `phase` (một vòng lặp đầy đủ là 1,0).
static func at_phase(id: String, phase: float) -> int:
	var seq: Array = (CLIPS[id] as Dictionary)["seq"]
	return int(seq[int(floor(fposmod(phase, 1.0) * seq.size())) % seq.size()])


## Vẽ đúng một ô tại vị trí liên tục `pos` (pos_time hoặc pos_phase). Không chồng mờ hai ô: chồng lên nhau thì
## chân hai tư thế hiện cùng lúc, trông như dế có ba chân.
static func draw_pos(ci: CanvasItem, tex: Texture2D, id: String, pos: float, at: Vector2, scale: float, flip: bool = false, tint: Color = Color.WHITE) -> void:
	var seq: Array = (CLIPS[id] as Dictionary)["seq"]
	draw(ci, tex, id, int(seq[int(floorf(pos)) % seq.size()]), at, scale, flip, tint)


## Hình chữ nhật đích của một ô: điểm neo rơi đúng `at`. Lật ngang thì bề rộng âm; Godot vẫn vẽ từ mép TRÁI `position` sang phải,
## nên mép trái phải đặt cách điểm neo (CELL - pivot.x) ô (đặt theo pivot.x như lúc không lật thì Mèn trượt sang phải cả nửa ô).
static func dest_rect(id: String, at: Vector2, scale: float, flip: bool) -> Rect2:
	var pv: Vector2 = (CLIPS[id] as Dictionary)["pivot"]
	var y := at.y - pv.y * scale
	if flip:
		return Rect2(at.x - (CELL - pv.x) * scale, y, -CELL * scale, CELL * scale)
	return Rect2(at.x - pv.x * scale, y, CELL * scale, CELL * scale)


## Vẽ ô `cell` của atlas `tex`, điểm neo đặt ở `at`, `scale` là số điểm ảnh màn hình trên một điểm ảnh gốc.
## flip lật ngang quanh điểm neo.
static func draw(ci: CanvasItem, tex: Texture2D, id: String, cell: int, at: Vector2, scale: float, flip: bool = false, tint: Color = Color.WHITE) -> void:
	var c: Dictionary = CLIPS[id]
	var cols: int = c["cols"]
	var src := Rect2(float(cell % cols) * CELL, float(cell / cols) * CELL, CELL, CELL)
	var dest := dest_rect(id, at, scale, flip)
	ci.draw_texture_rect_region(tex, dest, src, tint)
