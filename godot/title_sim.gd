class_name TitleSim
## Màn mở đầu: ảnh nền Dế Mèn, sau một lúc (hoặc khi chạm) trang nhật ký trượt từ phải vào
## với các mục Tiếp tục, Nhật ký, Cài đặt. Thuần logic, kiểm thử không cần màn hình.

## Sau chừng này giây tự mở trang nhật ký, không cần chạm.
const OPEN_AFTER := 1.2
## Thời gian trang trượt hết quãng (giây).
const SLIDE_TIME := 0.45
## Trang đã trượt gần hết thì mới nhận chạm vào các mục.
const READY_AT := 0.92

var t := 0.0
## 0 = trang ẩn, 1 = trang đã mở hết.
var slide := 0.0
var open := false
## "menu", "diary", "settings" hoặc "policy".
var page := "menu"
## Đã có tiến trình: nút chính ghi "Tiếp tục" thay cho "Bắt đầu".
var has_progress := false
## Sự kiện cho main: "play", "lang", "sound", "studio" (mở trang web của studio), "policy_web" (mở trang chính sách riêng tư).
var events: Array = []


func step(dt: float) -> void:
	t += dt
	if not open and t >= OPEN_AFTER:
		open = true
	slide = move_toward(slide, 1.0 if open else 0.0, dt / SLIDE_TIME)


## Dạng trơn của `slide` (chậm đầu, chậm cuối) dùng để đặt vị trí trang.
func eased() -> float:
	return smoothstep(0.0, 1.0, slide)


func ready() -> bool:
	return slide >= READY_AT


func press(id: String) -> void:
	if not open:
		open = true
		return
	if not ready():
		return
	match id:
		"play":
			events.append("play")
		"diary", "settings", "policy":
			page = id
		"back":
			page = "menu"
		"lang", "sound", "studio", "policy_web":
			events.append(id)
