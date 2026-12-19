class_name PastureSim
extends RefCounted
## Bãi Cỏ Sương: nơi hái cỏ non và hứng giọt sương (chuyển từ meadow.js trong Bai_Co_Suong_Kit của họa sĩ).
## Dế Mèn đi tự do trên một mặt phẳng 2.5D cố định (tọa độ màn 1280 x 720): bờ trái, cầu gỗ, bờ phải.
## Chạm vào chỗ nào thì Mèn đi tới đó, qua cầu nếu cần, hoặc giữ mũi tên / WASD; tới gần cỏ, sương là tự nhặt.
## Mỗi lượt có 5 cỏ non và 5 giọt sương; nhặt hết thì "đầy giỏ", bấm hái lượt mới.
## Thứ nhặt được vào kho ở hang (HomeSim.collect); kho đầy thì để lại, hết chỗ mới nhặt tiếp.
## Thuần mô phỏng, kiểm thử được; lớp vẽ là PastureView.

## Tốc độ đi (điểm ảnh mỗi giây, đã tính độ dẹt phối cảnh): kit gốc 288, chậm lại cho nhịp bước vừa mắt.
const SPEED := 190.0
## Khoảng nhặt, và độ dẹt phối cảnh: chiều dọc "dài" gấp bấy nhiêu lần so với chiều ngang.
const REACH := 49.0
const SQUASH := 1.45
const START := Vector2(483, 386)
const KINDS := ["grass", "dew"]
## Mỗi lượt: loại (0 cỏ, 1 sương), x, y.
const SITES := [
	[0, 212, 372], [1, 359, 277], [0, 535, 215], [1, 725, 212], [0, 779, 378],
	[1, 609, 502], [0, 360, 482], [1, 1075, 259], [0, 1160, 333], [1, 1076, 396],
]
## Ba vùng đi được: bờ trái, cầu, bờ phải; chồng lên nhau ở hai đầu cầu.
const ZONES := [
	[Vector2(91, 339), Vector2(153, 273), Vector2(490, 137), Vector2(713, 110), Vector2(818, 154), Vector2(863, 258),
		Vector2(858, 435), Vector2(758, 548), Vector2(556, 604), Vector2(289, 554), Vector2(139, 492)],
	[Vector2(839, 282), Vector2(1036, 256), Vector2(1039, 296), Vector2(838, 321)],
	[Vector2(1010, 235), Vector2(1132, 136), Vector2(1213, 200), Vector2(1215, 342), Vector2(1101, 438), Vector2(1040, 416),
		Vector2(1007, 299)],
]
## Hai đầu cầu: từ bờ trái sang bờ phải phải đi qua lần lượt hai điểm này.
const GATES := [Vector2(850, 300), Vector2(1020, 278)]
const FX_TIME := 0.85
const MSG_TIME := 1.6

## Kho ở hang (đặt từ ngoài vào): nhặt được thì vào đây.
var home: HomeSim
var pos := START
var dir := 1
var walking := false
## Quãng đường đã đi (tính theo độ dẹt), để nhịp chân khớp bước.
var dist := 0.0
var route: Array[Vector2] = []
## Chỉ số các chỗ đã nhặt trong lượt này.
var flags: Array[int] = []
var done := false
var age := 0.0
## Hiệu ứng vừa nhặt: {"x", "y", "k", "start"}.
var fx: Array[Dictionary] = []
## Thông báo ngắn (khóa chữ) và thời gian còn lại.
var msg := ""
var msg_left := 0.0
## Số lượt đã hái xong trong lần chơi này.
var rounds := 0
## Sự kiện của bước vừa chạy: grass, dew, full, level, done, click, leave.
var events: Array[String] = []


func _init() -> void:
	home = HomeSim.new()


## Mở màn. Lượt dở dang thì giữ nguyên (đã nhặt gì vẫn còn); lượt đã đầy thì vào lượt mới.
func open() -> void:
	if done:
		new_round()
	pos = START
	route.clear()
	walking = false
	msg = ""
	msg_left = 0.0
	events.clear()


func new_round() -> void:
	flags.clear()
	done = false
	route.clear()
	fx.clear()
	pos = START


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


## Vùng đứng của điểm q: 0 bờ trái, 1 cầu, 2 bờ phải, -1 ngoài đường đi.
static func side(q: Vector2) -> int:
	if _inside(q, ZONES[0]):
		return 0
	if _inside(q, ZONES[2]):
		return 2
	if _inside(q, ZONES[1]):
		return 1
	return -1


## Khoảng cách có tính độ dẹt phối cảnh.
static func gap(a: Vector2, b: Vector2) -> float:
	return Vector2(b.x - a.x, (b.y - a.y) * SQUASH).length()


## Cỡ vẽ ô dáng đi tại độ sâu y (xa thì nhỏ).
static func body_size(y: float) -> float:
	return 117.0 + y * 0.072


func _say(key: String) -> void:
	msg = key
	msg_left = MSG_TIME


## Chạm vào điểm q: đi tới đó, qua cầu nếu khác bờ.
func go(q: Vector2) -> void:
	var a := side(pos)
	var b := side(q)
	if b < 0:
		_say("pa_pick")
		return
	route.clear()
	if a < b:
		for n in range(a, b):
			route.append(GATES[n])
	elif a > b:
		for n in range(a - 1, b - 1, -1):
			route.append(GATES[n])
	route.append(q)


## Chạm ở (x, y) trên màn: chạm vào cỏ, sương chưa nhặt thì tới đúng chỗ đó.
func tap(x: float, y: float) -> void:
	if done:
		return
	for i in SITES.size():
		if flags.has(i):
			continue
		var s: Array = SITES[i]
		if Vector2(float(s[1]) - x, float(s[2]) - 24.0 - y).length() < 55.0:
			go(Vector2(float(s[1]), float(s[2])))
			return
	go(Vector2(x, y))


func press(k: String) -> void:
	if k == "again" and done:
		new_round()
		events.append("click")
	elif k == "leave":
		events.append("leave")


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
			route.clear()
			walking = false
			events.append("done")


## held: left, right, up, down (bàn phím hay nút).
func step(dt: float, held: Dictionary) -> void:
	events.clear()
	age += dt
	msg_left = maxf(0.0, msg_left - dt)
	fx.assign(fx.filter(func(z: Dictionary) -> bool: return age - float(z["start"]) < FX_TIME))
	walking = false
	home.step(dt)
	if done:
		_pull_home()
		return
	var dx := int(bool(held.get("right", false))) - int(bool(held.get("left", false)))
	var dy := int(bool(held.get("down", false))) - int(bool(held.get("up", false)))
	var next := pos
	if dx != 0 or dy != 0:
		route.clear()
		var d := dt * SPEED / Vector2(dx, dy).length()
		var x := pos.x + d * dx
		var y := pos.y + d * dy / SQUASH
		for q in [Vector2(x, y), Vector2(x, pos.y), Vector2(pos.x, y)]:
			if side(q) >= 0 and gap(q, pos) > 0.01:
				next = q
				break
	elif not route.is_empty():
		var q: Vector2 = route[0]
		var l := gap(pos, q)
		var r := minf(1.0, dt * SPEED / maxf(l, 0.0001))
		next = pos + (q - pos) * r
		if l < 1.0 or r >= 1.0:
			route.remove_at(0)
	if absf(next.x - pos.x) > 0.1:
		dir = 1 if next.x > pos.x else -1
	var moved := gap(next, pos)
	dist += moved
	walking = moved > 0.1
	pos = next
	_pickup()
	_pull_home()


func _pull_home() -> void:
	events.append_array(home.events)
	home.events.clear()
