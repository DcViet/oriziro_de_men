class_name TitleSim
## Màn mở đầu: tranh Dế Mèn chạm giọt sương, tên game và ba nút (Tiếp tục/Bắt đầu, Nhật ký, Cài đặt) theo bộ giao diện 01
## của họa sĩ. Bấm Nhật ký, Cài đặt hoặc Chính sách thì trang nhật ký trượt từ phải vào. Thuần logic, kiểm thử không cần màn hình.

## Thời gian trang trượt hết quãng (giây).
const SLIDE_TIME := 0.45
## Trang đã trượt gần hết thì mới nhận chạm vào các mục.
const READY_AT := 0.92

var t := 0.0
## 0 = trang ẩn, 1 = trang đã mở hết.
var slide := 0.0
## "menu" (ba nút trên tranh), "diary", "settings" hoặc "policy" (trang nhật ký trượt vào).
var page := "menu"
## Trang đang hiện (hoặc đang trượt ra): giữ nội dung đến khi trang trượt hẳn ra ngoài.
var shown := "diary"
## Đã có tiến trình: nút chính ghi "Tiếp tục" thay cho "Bắt đầu".
var has_progress := false
## Sự kiện cho main: "play", "lang", "sound", "studio" (mở trang web của studio), "policy_web" (mở trang chính sách riêng tư).
var events: Array = []


func step(dt: float) -> void:
	t += dt
	slide = move_toward(slide, 0.0 if page == "menu" else 1.0, dt / SLIDE_TIME)


## Dạng trơn của `slide` (chậm đầu, chậm cuối) dùng để đặt vị trí trang.
func eased() -> float:
	return smoothstep(0.0, 1.0, slide)


## Nhận chạm các mục: ở menu thì khi trang đã gập hẳn, ở trang nhật ký thì khi đã trượt gần hết.
func ready() -> bool:
	return slide <= 0.0 if page == "menu" else slide >= READY_AT


func press(id: String) -> void:
	if not ready():
		return
	match id:
		"play":
			if page == "menu":
				events.append("play")
		"diary", "settings", "policy":
			if page == "menu" or id == "policy":
				page = id
				shown = id
		"back":
			# Trang Chính sách mở từ Cài đặt thì quay về Cài đặt; còn lại về menu.
			if page == "policy":
				page = "settings"
				shown = "settings"
			else:
				page = "menu"
		"lang", "sound", "studio", "policy_web":
			if page != "menu" or id == "studio":
				events.append(id)
