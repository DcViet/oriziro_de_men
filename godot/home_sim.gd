class_name HomeSim
extends RefCounted
## Kho ở "Hang của tôi": cỏ, sương, kinh nghiệm (XP) và cấp. VillageSim điều khiển (Dế Mèn đi tới
## chỗ hái, bấm E); lớp này chỉ giữ luật kho. Thuần mô phỏng, kiểm thử được.
##
## Luật (giả định để chơi thử, chỉnh ở các hằng số):
##   Hái cỏ mất 1 giây, được 2 cỏ, 2 XP. Hứng sương mất 2 giây, được 1 sương, 3 XP.
##   Mỗi kho chứa Progress.capacity(cấp). Kho đầy thì không làm tiếp loại đó.
##   Sương nhặt được khi chạy cũng vào kho (xem reward_run).

const GRASS_TIME := 1.0
const DEW_TIME := 2.0
const GRASS_GAIN := 2
const DEW_GAIN := 1
const XP_GRASS := 2
const XP_DEW := 3
const MSG_TIME := 2.2

var grass := 0
var dew := 0
var xp := 0
## "" (rảnh), "grass", "dew": việc đang làm; t là số giây đã làm.
var busy := ""
var t := 0.0
## Thông báo ngắn (khóa chữ) và thời gian còn lại.
var msg := ""
var msg_left := 0.0
## Hiệu ứng "+n" vừa nhận: {"kind", "n"} và tuổi (giây); age < 0 là không có.
var pop := {}
var pop_age := -1.0
var now := 0.0
## Sự kiện của bước vừa chạy: start, grass, dew, full, level.
var events: Array[String] = []


func level() -> int:
	return Progress.level_of(xp)


func cap() -> int:
	return Progress.capacity(level())


func stock(kind: String) -> int:
	return grass if kind == "grass" else dew


func is_full(kind: String) -> bool:
	return stock(kind) >= cap()


func duration(kind: String) -> float:
	return GRASS_TIME if kind == "grass" else DEW_TIME


## Phần trăm công việc đang làm (0 nếu rảnh).
func work_fraction() -> float:
	return clampf(t / duration(busy), 0.0, 1.0) if busy != "" else 0.0


func start(kind: String) -> bool:
	if busy != "":
		return false
	if is_full(kind):
		events.append("full")
		msg = "h_full_" + kind
		msg_left = MSG_TIME
		return false
	busy = kind
	t = 0.0
	events.append("start")
	return true


func _gain_xp(n: int) -> void:
	var before := level()
	xp += n
	if level() > before:
		events.append("level")


func _finish() -> void:
	var kind := busy
	var gain := GRASS_GAIN if kind == "grass" else DEW_GAIN
	var room := cap() - stock(kind)
	var got := mini(gain, room)
	if kind == "grass":
		grass += got
	else:
		dew += got
	pop = {"kind": kind, "n": got}
	pop_age = 0.0
	events.append(kind)
	busy = ""
	t = 0.0
	_gain_xp(XP_GRASS if kind == "grass" else XP_DEW)


func step(dt: float) -> void:
	events.clear()
	now += dt
	msg_left = maxf(0.0, msg_left - dt)
	if pop_age >= 0.0:
		pop_age += dt
		if pop_age > 1.0:
			pop_age = -1.0
	if busy != "":
		t += dt
		if t >= duration(busy):
			_finish()


## Thưởng sau một trận đấu thắng: cỏ, sương vào kho (vừa chứa) và XP; thắng lần đầu thêm 40 XP.
func reward_duel(grass_n: int, dew_n: int, first: bool) -> void:
	grass = mini(grass + grass_n, maxi(grass, cap()))
	dew = mini(dew + dew_n, maxi(dew, cap()))
	_gain_xp(12 + (40 if first else 0))


## Thưởng XP lần đầu mở đường về Chợ Lá.
func reward_road() -> void:
	_gain_xp(40)


## Thoát Lão Chả lần đầu.
func reward_chase() -> void:
	_gain_xp(40)


## Giữ được Gốc Đa lần đầu.
func reward_siege() -> void:
	_gain_xp(60)


## Thưởng sau một lượt chạy: sương nhặt được vào kho (vừa chứa), XP theo sương và số sao.
func reward_run(dew_picked: int, star_count: int) -> void:
	dew = mini(dew + dew_picked, maxi(dew, cap()))
	_gain_xp(dew_picked * 2 + star_count * 10)

