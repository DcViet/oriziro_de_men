class_name SpriteSpec
## Hợp đồng giữa họa sĩ và game: mỗi sprite có CHIỀU RỘNG trong thế giới game (đơn vị
## 960x540) và ĐIỂM NEO tính theo tỉ lệ của ảnh. Game tự co ảnh theo chiều rộng, giữ
## nguyên tỉ lệ, nên họa sĩ xuất PNG ở độ phân giải nào cũng được (khuyến nghị 3x, xem
## docs/ART_SPEC.md); chỉ cần giữ ĐÚNG TỈ LỆ KHUNG và đặt nhân vật đúng chỗ neo.
##
## "w": chiều rộng khi vẽ trong game. "ax", "ay": điểm neo, 0..1 trên chiều rộng/cao ảnh.
## Điểm neo là chỗ game đặt sprite: chân (nhân vật, vật cản), tâm (hạt sương, mạng nhện).
## Tỉ lệ khung "ratio" = rộng : cao, chỉ để tra cứu và kiểm thử.

const SPECS := {
	"chars/cuoc_up": {"w": 451.0, "ax": 0.656, "ay": 0.959, "ratio": 820.0 / 580.0},
	"chars/cuoc_down": {"w": 451.0, "ax": 0.656, "ay": 0.959, "ratio": 820.0 / 580.0},
	"props/rock": {"w": 62.4, "ax": 0.5, "ay": 0.935, "ratio": 260.0 / 214.0},
	"props/thorn": {"w": 87.4, "ax": 0.5, "ay": 0.926, "ratio": 380.0 / 190.0},
	"props/puddle": {"w": 135.7, "ax": 0.5, "ay": 0.585, "ratio": 580.0 / 130.0},
	"props/dragonfly_a": {"w": 108.0, "ax": 0.417, "ay": 0.476, "ratio": 360.0 / 210.0},
	"props/dragonfly_b": {"w": 108.0, "ax": 0.417, "ay": 0.476, "ratio": 360.0 / 210.0},
	"props/web": {"w": 104.0, "ax": 0.5, "ay": 0.553, "ratio": 260.0 / 340.0},
	"props/dew": {"w": 27.7, "ax": 0.5, "ay": 0.596, "ratio": 84.0 / 104.0},
}


## Dế Mèn: bộ chuyển động do họa sĩ giao (khung 512x512, neo chung ở (256, 492)).
## Hướng trái là ảnh lật nên chỉ nhập hướng phải. Thời lượng từng khung (ms) lấy từ animations.json của họa sĩ.
const DEMEN := {"w": 96.0, "ax": 0.5, "ay": 0.9609375, "ratio": 1.0}
const DEMEN_ANIMS := {
	"walk_right": {"ms": [110, 90, 100, 110, 90, 100], "loop": true},
	"jump_right": {"ms": [130, 85, 100, 130, 105, 130], "loop": false},
	"sit_right": {"ms": [100, 80, 90, 100, 115, 300], "loop": false},
	"punch_right": {"ms": [110, 95, 60, 90, 85, 120], "loop": false},
	"kick_right": {"ms": [110, 90, 65, 105, 90, 120], "loop": false},
}


## Hợp đồng của một sprite theo tên file; khung hình của Dế Mèn dùng chung một hợp đồng.
static func spec_of(name: String) -> Dictionary:
	if name.begins_with("demen/"):
		return DEMEN
	return SPECS[name]
