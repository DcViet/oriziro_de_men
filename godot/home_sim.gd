class_name HomeSim
extends RefCounted
## Kho ở "Hang của tôi": cỏ, sương, kinh nghiệm (XP) và cấp. VillageSim điều khiển (Dế Mèn đi tới
## chỗ hái, bấm E); lớp này chỉ giữ luật kho. Thuần mô phỏng, kiểm thử được.
##
## Luật (giả định để chơi thử, chỉnh ở các hằng số):
##   Cỏ, sương nay lấy ở Bãi Cỏ Sương (PastureSim, collect): mỗi món một lần chạm, 1 cỏ được 1 XP, 1 sương được 3 XP.
##   (Cách hái giữ nút cũ, start/step: hái cỏ mất 1 giây được 2 cỏ, hứng sương mất 2 giây được 1 sương, nay không còn chỗ dùng ở làng.)
##   Sức chứa mỗi kho (cỏ, sương) = sức chứa theo cấp kho thức ăn (PANTRY_CAP) + 1 cho mỗi cấp của Dế Mèn từ cấp 2.
##   Nâng kho tốn tài nguyên nhiệm vụ (JournalSim.PANTRY_COST); nhiệm vụ cho cả tài nguyên lẫn XP.
##   Kho đầy thì không nhặt, hái thêm loại đó.
##   Đấu võ đài và đi Chợ Lá đều tiêu hao cỏ, sương (xem duel_cost, ROAD_COST).

const GRASS_TIME := 1.0
const DEW_TIME := 2.0
const GRASS_GAIN := 2
const DEW_GAIN := 1
const XP_GRASS := 2
const XP_DEW := 3
## XP mỗi món nhặt ở Bãi Cỏ Sương: một lượt đủ 5 cỏ, 5 sương được 20 XP.
const XP_PICK_GRASS := 1
const XP_PICK_DEW := 3
const MSG_TIME := 2.2

var grass := 0
var dew := 0
var xp := 0
## Cấp kho thức ăn (0 là kho gỗ ban đầu); mỗi cấp tăng sức chứa cỏ và sương.
var pantry := 0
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


## Sức chứa mỗi loại (cỏ, sương) theo cấp kho thức ăn.
const PANTRY_CAP := [12, 20, 30, 42, 56, 72]
## Mới chơi: kho đầy một nửa.
const START_STOCK := 6


## Chi phí mỗi lần ra khỏi hang, dạng [cỏ, sương]. Trả trước khi bắt đầu, thua hay bỏ giữa chừng
## cũng không hoàn lại; muốn đi tiếp phải về hang hái cỏ, hứng sương. Mức nào cũng nhỏ hơn sức chứa
## ở cấp 1 (11), nên kho đầy luôn đủ cho mọi lượt.
const ROAD_COST := [4, 2]


## Một trận ở võ đài với đối thủ i: 2 cỏ, 1 sương cho đối thủ đầu, mỗi bậc thêm 1 cỏ, 1 sương.
static func duel_cost(i: int) -> Array:
	return [2 + i, 1 + i]


## Hồi sức sau khi thua (xem quảng cáo hoặc chờ): kho cỏ, sương chỉ được bù tới một nửa sức chứa, không bao giờ bớt đi.
const RECOVER_FRAC := 0.5
## Chờ bao nhiêu giây (giờ thật) thì được nhận.
const RECOVER_WAIT := 180.0


func recover_goal() -> int:
	return ceili(cap() * RECOVER_FRAC)


## Còn loại nào dưới một nửa sức chứa thì còn hồi được.
func can_recover() -> bool:
	return grass < recover_goal() or dew < recover_goal()


## Bù cỏ, sương lên một nửa sức chứa. Trả true nếu có thêm gì.
func recover() -> bool:
	if not can_recover():
		return false
	grass = maxi(grass, recover_goal())
	dew = maxi(dew, recover_goal())
	events.append("recover")
	return true


## Thời gian chờ còn lại (giây) khi đã bấm chờ lúc `at` (unix, 0 là chưa chờ): -1 chưa chờ, 0 đã đủ giờ, còn lại là số giây.
static func wait_left(at: float, now_s: float) -> float:
	if at <= 0.0:
		return -1.0
	return maxf(0.0, at + RECOVER_WAIT - now_s)


## Đủ cỏ và sương để trả chưa.
func can_pay(cost: Array) -> bool:
	return grass >= int(cost[0]) and dew >= int(cost[1])


## Thiếu gì: "" (đủ), "grass", "dew" hoặc "both".
func lack(cost: Array) -> String:
	var g := grass < int(cost[0])
	var d := dew < int(cost[1])
	if g and d:
		return "both"
	return "grass" if g else ("dew" if d else "")


## Trả chi phí. Không đủ thì không trừ gì, trả false.
func pay(cost: Array) -> bool:
	if not can_pay(cost):
		return false
	grass -= int(cost[0])
	dew -= int(cost[1])
	events.append("spend")
	return true


func level() -> int:
	return Progress.level_of(xp)


## Sức chứa mỗi kho: theo cấp kho thức ăn, cộng thêm 1 cho mỗi cấp của Dế Mèn từ cấp 2.
func cap() -> int:
	return PANTRY_CAP[clampi(pantry, 0, PANTRY_CAP.size() - 1)] + level() - 1


func pantry_max() -> bool:
	return pantry >= PANTRY_CAP.size() - 1


## Tăng một cấp kho thức ăn (JournalSim.upgrade_pantry đã thu tài nguyên nhiệm vụ).
func level_up_pantry() -> void:
	if not pantry_max():
		pantry += 1
		events.append("pantry")


## Cộng XP (nhiệm vụ, thắng đấu...); lên cấp thì sức chứa kho tăng.
func add_xp(n: int) -> void:
	_gain_xp(n)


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


## Nhặt một cỏ non hoặc giọt sương ở Bãi Cỏ Sương (PastureSim): vào kho ngay, kho đầy thì không nhặt, trả false.
func collect(kind: String) -> bool:
	if is_full(kind):
		events.append("full")
		msg = "h_full_" + kind
		msg_left = MSG_TIME
		return false
	if kind == "grass":
		grass += 1
	else:
		dew += 1
	events.append(kind)
	_gain_xp(XP_PICK_GRASS if kind == "grass" else XP_PICK_DEW)
	return true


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

