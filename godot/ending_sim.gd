class_name EndingSim
extends RefCounted
## Đoạn kết sau trận thủ thành: chữ cuối game, rồi cảnh bí mật mở sang phần II (cả làng ăn mừng,
## đất rung, chú mối bị thương bò lên, thành phố dưới lòng đất). Thuần mô phỏng, không đụng đồ họa.

## Các nhịp theo thứ tự và thời gian của mỗi nhịp (giây); 0 là đứng chờ người chơi.
const STEPS := ["credits", "party", "quake", "termite", "plea", "city", "title", "soon"]
const TIMES := {"credits": 15.0, "party": 4.0, "quake": 3.4, "termite": 2.8, "plea": 0.0, "city": 5.0, "title": 4.0, "soon": 0.0}
## Mới sang nhịp thì chưa nhận chạm, khỏi lỡ tay lướt qua.
const TAP_WAIT := 0.5

var step := "credits"
## Giây đã trôi trong nhịp này, và đồng hồ chung cho chuyển động nhỏ.
var t := 0.0
var elapsed := 0.0
## rumble (đất rung), plea (chú mối lên tiếng), title (hiện tên phần II), click, leave.
var events: Array[String] = []


func open() -> void:
	step = "credits"
	t = 0.0
	elapsed = 0.0
	events.clear()


func _go(to: String) -> void:
	step = to
	t = 0.0
	if to == "quake":
		events.append("rumble")
	elif to == "plea" or to == "title":
		events.append(to)


func _next() -> void:
	var i := STEPS.find(step)
	if i < STEPS.size() - 1:
		_go(STEPS[i + 1])


func advance(dt: float) -> void:
	t += dt
	elapsed += dt
	var long: float = TIMES[step]
	if long > 0.0 and t >= long:
		_next()


## Nút và chạm: next (chạm màn hình), skip (bỏ chữ cuối game, không bỏ cảnh bí mật), again (xem
## lại cảnh bí mật), leave (về Gốc Đa, chỉ ở màn cuối).
func press(k: String) -> void:
	match k:
		"next":
			if t >= TAP_WAIT:
				_next()
		"skip":
			if step == "credits":
				events.append("click")
				_go("party")
		"again":
			if step == "soon":
				events.append("click")
				_go("party")
		"leave":
			if step == "soon":
				events.append("leave")
