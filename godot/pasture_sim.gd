class_name PastureSim
extends RefCounted
## Bãi Cỏ Sương: điểm đến riêng (màn 2,5D) để hái cỏ non và hứng giọt sương (chuyển từ meadow.js trong Bai_Co_Suong_Kit của
## họa sĩ). Vào từ cửa Bãi Cỏ Sương ở Đồi cỏ, ra bằng đoạn mòn góc dưới trái thì về đúng chỗ cửa đó. Mặt phẳng 2.5D cố định
## (tọa độ màn 1280 x 720): bờ trái, cầu gỗ, bờ phải và đoạn mòn ra mép màn hình.
##
## Đi bằng cần điều khiển (hoặc WASD, mũi tên) như các map 2.5D khác. Đi tới gần cỏ, sương là tự nhặt.
## Mỗi lượt có 5 cỏ non và 5 giọt sương; nhặt hết thì bấm Hái lượt mới, hoặc ra rồi vào lại bãi.
## Thứ nhặt được vào kho ở hang (HomeSim.collect); kho đầy thì để lại, hết chỗ mới nhặt tiếp.
## Thuần mô phỏng, kiểm thử được; lớp vẽ là PastureView.

## Khoảng nhặt (theo cỡ Mèn hiện tại, tỉ lệ với Stage.body_size) và độ dẹt phối cảnh: chiều dọc "dài" gấp bấy nhiêu lần
## so với chiều ngang. Cỡ Mèn và tốc độ đi lấy ở Stage, dùng chung với các map 2,5D khác.
const REACH := 56.0
const SQUASH := 1.45
## Cần điều khiển nghiêng dưới mức này thì coi như đứng yên.
const DEADZONE := 0.08
## Chỉ đổi hướng mặt khi cần nghiêng ngang quá mức này: đi thẳng lên xuống mà cần rung nhẹ thì không quay qua quay lại.
const FACE_DEAD := 0.3
## Một bước dài bằng chừng này lần cỡ vẽ. Đi nhanh hơn ở làng (0,5) nên bước dài ra để chân không quá gấp (~2,6 bước mỗi giây).
const STEP_FRAC := 0.66
## Kẹt bờ (không nhích được) quá chừng này giây thì Mèn mới thôi đi, chuyển sang đứng nghỉ; trước đó giữ dáng đi, đỡ nháy.
const STALL_GRACE := 0.12
const KINDS := ["grass", "dew"]
## Mỗi lượt: loại (0 cỏ, 1 sương), x, y.
const SITES := [
	[0, 212, 372], [1, 359, 277], [0, 535, 215], [1, 725, 212], [0, 779, 378],
	[1, 609, 502], [0, 360, 482], [1, 1075, 259], [0, 1160, 333], [1, 1076, 396],
]
## Các vùng đi được; chồng lên nhau ở chỗ nối. Bờ trái, cầu, bờ phải, rồi đoạn mòn ra mép màn hình.
const ZONES := [
	[Vector2(91, 339), Vector2(153, 273), Vector2(490, 137), Vector2(713, 110), Vector2(818, 154), Vector2(863, 258),
		Vector2(858, 435), Vector2(758, 548), Vector2(556, 604), Vector2(289, 554), Vector2(139, 492)],
	[Vector2(839, 282), Vector2(1036, 256), Vector2(1039, 296), Vector2(838, 321)],
	[Vector2(1010, 235), Vector2(1132, 136), Vector2(1213, 200), Vector2(1215, 342), Vector2(1101, 438), Vector2(1040, 416),
		Vector2(1007, 299)],
	# Mòn vào từ Đồi cỏ: góc dưới trái lên tới bờ trái.
	[Vector2(0, 640), Vector2(70, 600), Vector2(160, 550), Vector2(250, 500), Vector2(320, 470), Vector2(330, 540),
		Vector2(250, 590), Vector2(160, 650), Vector2(80, 700), Vector2(40, 720), Vector2(0, 720)],
]
## Chạm vùng này là rời bãi, về Đồi cỏ (góc dưới trái).
const BACK_EXIT := Rect2(0, 655, 24, 65)
## Chỗ đứng khi vừa vào (trên đường mòn, ngoài tầm cần điều khiển ảo): người chơi cầm lái ngay.
const START := Vector2(290, 522)
## Mới vào thì chưa tính chạm lối ra trong chừng này giây.
const GRACE := 0.3
const FX_TIME := 0.85
const MSG_TIME := 1.6

## Kho ở hang (đặt từ ngoài vào): nhặt được thì vào đây.
var home: HomeSim
var pos := START
var dir := 1
var walking := false
## Quãng đường đã đi (tính theo độ dẹt).
var dist := 0.0
## Số bước đã đi (lẻ), cộng dồn từng khung theo cỡ vẽ ngay lúc đó: nhịp chân liên tục, không nhảy khi Mèn đi lên xuống làm cỡ đổi.
var steps := 0.0
var _stall := 0.0
## Chỉ số các chỗ đã nhặt trong lượt này.
var flags: Array[int] = []
var done := false
var age := 0.0
## Hiệu ứng vừa nhặt: {"x", "y", "k", "start"}.
var fx: Array[Dictionary] = []
## Thông báo ngắn (khóa chữ) và thời gian còn lại.
var msg := ""
var msg_left := 0.0
## Sự kiện của bước vừa chạy: grass, dew, full, level, done, click, back (về Đồi cỏ).
var events: Array[String] = []


func _init() -> void:
	home = HomeSim.new()


## Vào bãi. Lượt dở dang thì giữ nguyên; lượt đã đầy thì vào lượt mới.
func open() -> void:
	if done:
		new_round()
	pos = START
	dir = 1
	walking = false
	steps = 0.0
	_stall = 0.0
	age = 0.0
	fx.clear()
	msg = ""
	msg_left = 0.0
	events.clear()


func new_round() -> void:
	flags.clear()
	done = false
	fx.clear()


func stock(kind: int) -> int:
	var n := 0
	for i in flags:
		if int(SITES[i][0]) == kind:
			n += 1
	return n


static func _inside(q: Vector2, poly: Array) -> bool:
	var yes := false
	var j := poly.size() - 1
	for i in poly.size():
		var a: Vector2 = poly[i]
		var b: Vector2 = poly[j]
		if (a.y > q.y) != (b.y > q.y) and q.x < (b.x - a.x) * (q.y - a.y) / (b.y - a.y) + a.x:
			yes = not yes
		j = i
	return yes


## Đứng được ở q không (nằm trong một vùng đi được).
static func walkable(q: Vector2) -> bool:
	for z in ZONES:
		if _inside(q, z):
			return true
	return false


## Khoảng cách có tính độ dẹt phối cảnh.
static func gap(a: Vector2, b: Vector2) -> float:
	return Vector2(b.x - a.x, (b.y - a.y) * SQUASH).length()


## Cỡ vẽ ô dáng đi tại độ sâu y (xa thì nhỏ): dùng chung với mọi map 2,5D.
static func body_size(y: float) -> float:
	return Stage.body_size(y)


func _say(key: String) -> void:
	msg = key
	msg_left = MSG_TIME


func press(k: String) -> void:
	if k == "again" and done:
		new_round()
		events.append("click")
	elif k == "leave":
		events.append("back")


func _pickup() -> void:
	for i in SITES.size():
		var s: Array = SITES[i]
		if flags.has(i) or gap(pos, Vector2(float(s[1]), float(s[2]))) > REACH:
			continue
		var kind: String = KINDS[int(s[0])]
		if not home.collect(kind):
			if msg_left <= 0.0:
				_say("h_full_" + kind)
			continue
		flags.append(i)
		fx.append({"x": float(s[1]), "y": float(s[2]), "k": int(s[0]), "start": age})
		if flags.size() == SITES.size():
			done = true
			_say("pa_done")
			events.append("done")


## Hướng đi từ held: "dir" (Vector2, cần điều khiển, độ dài tối đa 1) hoặc left, right, up, down (phím).
static func heading(held: Dictionary) -> Vector2:
	var d := Vector2.ZERO
	if held.has("dir"):
		d = held["dir"]
	if d == Vector2.ZERO:
		d = Vector2(int(bool(held.get("right", false))) - int(bool(held.get("left", false))),
			int(bool(held.get("down", false))) - int(bool(held.get("up", false))))
	if d.length() > 1.0:
		d = d.normalized()
	return d if d.length() >= DEADZONE else Vector2.ZERO


func step(dt: float, held: Dictionary) -> void:
	events.clear()
	age += dt
	msg_left = maxf(0.0, msg_left - dt)
	fx.assign(fx.filter(func(z: Dictionary) -> bool: return age - float(z["start"]) < FX_TIME))
	walking = false
	home.step(dt)
	var d := heading(held)
	if d != Vector2.ZERO:
		var move := Vector2(d.x, d.y / SQUASH) * Stage.walk_speed(pos.y) * dt
		var want := pos + move
		var next := pos
		# Vướng bờ thì trượt dọc theo bờ: thử đi cả hai hướng, rồi chỉ ngang, rồi chỉ dọc.
		for q in [want, Vector2(want.x, pos.y), Vector2(pos.x, want.y)]:
			if walkable(q) and gap(q, pos) > 0.01:
				next = q
				break
		if absf(d.x) >= FACE_DEAD:
			dir = 1 if d.x > 0.0 else -1
		var moved := gap(next, pos)
		dist += moved
		steps += moved / (STEP_FRAC * body_size(next.y))
		pos = next
		# Giữ dáng đi khi đang cầm lái; chỉ khi kẹt hẳn một lúc mới đứng nghỉ.
		_stall = 0.0 if moved > 0.05 else _stall + dt
		walking = _stall < STALL_GRACE
	else:
		_stall = 0.0
	_pickup()
	_pull_home()
	if age > GRACE and BACK_EXIT.has_point(pos):
		events.append("back")


func _pull_home() -> void:
	events.append_array(home.events)
	home.events.clear()
