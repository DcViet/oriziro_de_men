class_name SiegeSim
extends RefCounted
## Trận cuối: thủ thành Gốc Đa. Đàn kiến đi theo con đường ngoằn ngoèo từ ổ kiến tới cửa hang; đặt
## đồng minh và cây vào 12 ô để chặn đủ 5 đợt. Luật và số liệu chuyển từ kit của họa sĩ
## (Thu_Thanh_Goc_Da_Kit: fort.js). Thuần mô phỏng, hệ 1280 x 720.
##
## Khác kit: thắng lần đầu được XP (bên ngoài trao); màn kết có nút "Về Gốc Đa" thay cho hai nút
## chơi lại màn cũ.

## Đường kiến đi, tính trên ảnh bản đồ gốc 1672 x 941.
const ROAD_PX: Array[Vector2] = [
	Vector2(142, 159), Vector2(213, 188), Vector2(310, 213), Vector2(530, 209), Vector2(835, 208),
	Vector2(1010, 206), Vector2(1220, 184), Vector2(1318, 189), Vector2(1392, 216), Vector2(1440, 259),
	Vector2(1461, 317), Vector2(1444, 367), Vector2(1393, 413), Vector2(1317, 432), Vector2(362, 432),
	Vector2(289, 453), Vector2(224, 493), Vector2(184, 552), Vector2(176, 612), Vector2(200, 657),
	Vector2(249, 689), Vector2(310, 705), Vector2(425, 703), Vector2(1150, 697), Vector2(1220, 703),
	Vector2(1355, 745), Vector2(1410, 750), Vector2(1488, 723)]
## 12 ô đặt quân.
const SPOTS: Array[Vector2] = [
	Vector2(218, 252), Vector2(365, 265), Vector2(498, 253), Vector2(817, 249), Vector2(988, 251),
	Vector2(244, 450), Vector2(404, 448), Vector2(716, 448), Vector2(883, 443), Vector2(608, 110),
	Vector2(263, 589), Vector2(928, 586)]
## Sáu loại quân: 0 Dế Mèn, 1 Dế Chũi, 2 Xén Tóc (đồng minh, đổi chỗ miễn phí), 3 Gai dẻ, 4 Hoa
## sương, 5 Nấm lửa (cây, mua bằng hạt).
const PRICE: Array[int] = [0, 0, 0, 35, 40, 55]
const RANGE: Array[float] = [162.0, 147.0, 182.0, 198.0, 173.0, 175.0]
const POWER: Array[float] = [21.0, 25.0, 41.0, 10.0, 6.0, 23.0]
const COOL: Array[float] = [0.65, 1.38, 1.13, 0.39, 0.87, 1.25]
const SPLASH: Array[float] = [49.0, 65.0, 0.0, 0.0, 46.0, 81.0]
## Ba loại kiến: đỏ, giáp, Kiến Vương.
const ENEMY_HP: Array[float] = [68.0, 142.0, 600.0]
const ENEMY_SPEED: Array[float] = [99.0, 73.0, 59.0]
const ENEMY_LEAK: Array[int] = [1, 2, 10]
const ENEMY_REWARD: Array[int] = [4, 8, 50]
## Năm đợt, mỗi ký tự một con.
const WAVES: Array[String] = ["000000000", "0010001000100", "0100100100100100", "11000110001100011001", "00110001001200110011000"]
const GATE := 10
const CASH := 115
const WAVE_BONUS := 28
const STORM_COOL := 15.0
const STORM_POWER := 74.0
const MAX_LEVEL := 3
const TICK := 1.0 / 120.0

## "plan" (giữa hai đợt), "fight", "help", "pause", "win", "loss".
var phase := "plan"
var _back := "plan"
var time := 0.0
var hp := GATE
var cash := CASH
var wave := 0
## 12 ô, rỗng là null; quân là {k, lv, ready, fired, dir, spent}.
var slots: Array = []
## Kiến đang trên đường: {k, hp, max, d, slow, stop, hit, pos, dir}.
var army: Array = []
## Vệt đánh: {from, to, k, t}.
var fx: Array = []
var speed := 1
## Thẻ đang chọn (-1: không), ô đang xem (-1: không).
var card := 3
var focus := -1
var storm_wait := 0.0
var kills := 0
## Cây được tặng từ hành trình (Gai dẻ, Hoa sương, Nấm lửa): trồng miễn phí một lần mỗi trận.
var stock: Array[int] = [0, 0, 0]
var _seeds: Array[int] = [0, 0, 0]
## Lời nhắc: khóa chữ, tham số, còn hiện bao lâu.
var msg := ""
var msg_arg := 0
var msg_time := 0.0
## Vừa thắng lần đầu (bên ngoài điền) để màn kết ghi XP thưởng.
var first_win := false
var _spawned := 0
var _next := 0.0
var _acc := 0.0
var _span: PackedFloat32Array = []
var _road: PackedVector2Array = []
## click, build, upgrade, sell, deny, wave, storm, kill, leak, cleared, won, lost, leave.
var events: Array[String] = []


func _init() -> void:
	for p in ROAD_PX:
		_road.append(p * Vector2(1280.0 / 1672.0, 720.0 / 941.0))
	_span.append(0.0)
	for i in range(1, _road.size()):
		_span.append(_span[i - 1] + _road[i].distance_to(_road[i - 1]))


## Bắt đầu trận mới. `seeds`: ba cây được tặng (0 hoặc 1).
func open(seeds: Array = [0, 0, 0]) -> void:
	for i in 3:
		_seeds[i] = 1 if int(seeds[i]) > 0 else 0
	_reset()


func _reset() -> void:
	phase = "plan"
	_back = "plan"
	time = 0.0
	hp = GATE
	cash = CASH
	wave = 0
	slots.clear()
	slots.resize(SPOTS.size())
	army.clear()
	fx.clear()
	speed = 1
	card = 3
	focus = -1
	storm_wait = 0.0
	kills = 0
	stock = _seeds.duplicate()
	msg = ""
	msg_time = 0.0
	first_win = false
	_spawned = 0
	_next = 0.0
	_acc = 0.0
	# Ba đồng minh đứng sẵn.
	var at := [1, 4, 7]
	for k in 3:
		slots[at[k]] = _unit(k)


static func _unit(k: int) -> Dictionary:
	return {"k": k, "lv": 1, "ready": 0.0, "fired": -5.0, "dir": 1, "spent": 0}


func length() -> float:
	return _span[_span.size() - 1]


## Điểm và hướng mặt trên đường ở quãng d.
func at(d: float) -> Array:
	var j := 1
	while j < _span.size() - 1 and _span[j] < d:
		j += 1
	var a := _road[j - 1]
	var b := _road[j]
	var r := (d - _span[j - 1]) / (_span[j] - _span[j - 1])
	return [a.lerp(b, r), -1 if b.x < a.x else 1]


## Đang sửa soạn hoặc đang đánh (không bị bảng che).
func playing() -> bool:
	return phase == "plan" or phase == "fight"


func price(k: int) -> int:
	if k >= 3 and stock[k - 3] > 0:
		return 0
	return PRICE[k]


static func upgrade_cost(u: Dictionary) -> int:
	return int(u["lv"]) * 35 + (15 if int(u["k"]) < 3 else 0)


static func sell_value(u: Dictionary) -> int:
	return int(floor(int(u["spent"]) * 0.7))


func range_of(u: Dictionary) -> float:
	return RANGE[u["k"]] + 12.0 * (int(u["lv"]) - 1)


## Số kiến còn phải hạ trong đợt đang đánh.
func left() -> int:
	return WAVES[wave - 1].length() - _spawned + army.size() if wave > 0 else 0


func _tell(key: String, arg: int = 0) -> void:
	msg = key
	msg_arg = arg
	msg_time = 2.1


## Nút: card0..card5, spot0..spot11, none (chạm chỗ trống), up, alt (đổi chỗ hoặc bán), storm,
## wave, speed, help, pause, resume, again, home (về hang, chỉ khi tạm dừng), leave, ending (chỉ khi đã thắng).
func press(id: String) -> void:
	if id == "leave":
		events.append("leave")
		return
	if id == "home":
		# Về hang giữa trận: chỉ ở bảng Tạm dừng; trận giữ nguyên, quay lại sau từ Đồi cỏ.
		if phase == "pause":
			events.append("home")
		return
	if not playing():
		if id == "resume" and (phase == "help" or phase == "pause"):
			phase = _back
			events.append("click")
		elif id == "ending" and phase == "win":
			events.append("ending")
		elif id == "again" and (phase == "win" or phase == "loss" or phase == "pause"):
			_reset()
			events.append("click")
		return
	if id == "help" or id == "pause":
		_back = phase
		phase = id
		events.append("click")
	elif id == "speed":
		speed = 3 - speed
		events.append("click")
	elif id.begins_with("card"):
		_choose(int(id.substr(4)))
		events.append("click")
	elif id.begins_with("spot"):
		_place(int(id.substr(4)))
	elif id == "up":
		_upgrade()
	elif id == "alt":
		_alt()
	elif id == "storm":
		_storm()
	elif id == "wave":
		_start_wave()
	elif id == "none":
		focus = -1
		card = -1
		msg_time = 0.0


func _choose(k: int) -> void:
	focus = -1
	card = k
	msg_time = 0.0


func _place(i: int) -> void:
	var u: Variant = slots[i]
	if u != null:
		card = -1
		focus = -1 if focus == i else i
		msg_time = 0.0
		events.append("click")
		return
	var k := card
	if k < 0:
		_tell("td_pick")
		events.append("deny")
		return
	if k < 3:
		# Đồng minh chỉ đổi chỗ.
		for j in slots.size():
			if slots[j] != null and int(slots[j]["k"]) == k:
				slots[i] = slots[j]
				slots[j] = null
				break
		if slots[i] == null:
			return
	else:
		var n := price(k)
		if cash < n:
			_tell("td_poor")
			events.append("deny")
			return
		cash -= n
		if n == 0:
			stock[k - 3] -= 1
		slots[i] = _unit(k)
		slots[i]["spent"] = n
	focus = -1
	card = -1
	msg_time = 0.0
	events.append("build")


func _upgrade() -> void:
	if focus < 0 or slots[focus] == null:
		return
	var u: Dictionary = slots[focus]
	if int(u["lv"]) >= MAX_LEVEL:
		return
	var n := upgrade_cost(u)
	if cash < n:
		_tell("td_poor_up")
		events.append("deny")
		return
	cash -= n
	u["spent"] += n
	u["lv"] += 1
	msg_time = 0.0
	events.append("upgrade")


## Đồng minh: cầm lên để đổi chỗ. Cây: bán lấy 70% số hạt đã trả.
func _alt() -> void:
	if focus < 0 or slots[focus] == null:
		return
	var u: Dictionary = slots[focus]
	if int(u["k"]) < 3:
		_choose(u["k"])
		events.append("click")
		return
	cash += sell_value(u)
	slots[focus] = null
	focus = -1
	events.append("sell")


func _start_wave() -> void:
	if phase != "plan" or wave >= WAVES.size():
		return
	phase = "fight"
	wave += 1
	_spawned = 0
	_next = 0.0
	focus = -1
	card = -1
	msg_time = 0.0
	events.append("wave")


## Bão lá: đánh mọi con kiến trên đường và làm chậm.
func _storm() -> void:
	if phase != "fight" or storm_wait > 0.0 or army.is_empty():
		return
	storm_wait = STORM_COOL
	for v in army:
		_damage(v, STORM_POWER)
		v["slow"] = 2.0
		var p: Vector2 = v["pos"]
		fx.append({"from": p + Vector2(0, -105), "to": p, "k": 6, "t": 0.36})
	events.append("storm")


func _damage(v: Dictionary, n: float) -> void:
	if float(v["hp"]) <= 0.0:
		return
	v["hp"] -= n
	v["hit"] = 0.12
	if float(v["hp"]) <= 0.0:
		cash += ENEMY_REWARD[v["k"]]
		kills += 1
		events.append("kill")


func step(dt: float) -> void:
	if not playing():
		return
	_acc += dt * speed
	while _acc >= TICK:
		_acc -= TICK
		_tick(TICK)
		if not playing():
			_acc = 0.0
			return


func _tick(dt: float) -> void:
	time += dt
	msg_time -= dt
	if phase != "fight":
		return
	storm_wait = maxf(0.0, storm_wait - dt)
	var seq := WAVES[wave - 1]
	_next -= dt
	if _spawned < seq.length() and _next <= 0.0:
		var k := int(seq[_spawned])
		_spawned += 1
		var life := (1.0 + 0.38 * (wave - 1)) * ENEMY_HP[k]
		var start := at(0.0)
		army.append({"k": k, "hp": life, "max": life, "d": 0.0, "slow": 0.0, "stop": 0.0, "hit": 0.0, "pos": start[0], "dir": start[1]})
		_next = 1.5 if k == 2 else 1.03 - 0.087 * wave
	for v in army:
		if float(v["hp"]) <= 0.0:
			continue
		v["hit"] -= dt
		v["stop"] -= dt
		v["slow"] -= dt
		if float(v["stop"]) <= 0.0:
			v["d"] += dt * (ENEMY_SPEED[v["k"]] + wave * 5) * (0.55 if float(v["slow"]) > 0.0 else 1.0)
		var here := at(v["d"])
		v["pos"] = here[0]
		v["dir"] = here[1]
		if float(v["d"]) >= length():
			hp = maxi(0, hp - ENEMY_LEAK[v["k"]])
			v["hp"] = 0.0
			events.append("leak")
	if hp == 0:
		phase = "loss"
		events.append("lost")
		return
	_fire()
	for f in fx:
		f["t"] -= dt
	fx = fx.filter(func(f: Dictionary) -> bool: return float(f["t"]) > 0.0)
	army = army.filter(func(v: Dictionary) -> bool: return float(v["hp"]) > 0.0)
	if _spawned == seq.length() and army.is_empty():
		fx.clear()
		cash += WAVE_BONUS
		storm_wait = 0.0
		focus = -1
		card = -1
		if wave == WAVES.size():
			phase = "win"
			events.append("won")
		else:
			phase = "plan"
			_tell("td_cleared", wave)
			events.append("cleared")


## Mỗi quân hết thời gian chờ thì đánh con kiến đi xa nhất trong tầm.
func _fire() -> void:
	for i in slots.size():
		var u: Variant = slots[i]
		if u == null or float(u["ready"]) > time:
			continue
		var spot := SPOTS[i]
		var k: int = u["k"]
		var target: Variant = null
		var reach := range_of(u)
		for v in army:
			if float(v["hp"]) > 0.0 and (v["pos"] as Vector2).distance_to(spot) <= reach and (target == null or float(target["d"]) < float(v["d"])):
				target = v
		if target == null:
			continue
		var mark: Vector2 = target["pos"]
		u["dir"] = -1 if mark.x < spot.x else 1
		u["fired"] = time
		u["ready"] = time + COOL[k]
		fx.append({"from": spot + Vector2(0, -31), "to": mark + Vector2(0, -16), "k": k, "t": 0.24})
		var splash := SPLASH[k]
		for v in army:
			var near := splash > 0.0 and (v["pos"] as Vector2).distance_to(mark) < splash
			if not (is_same(v, target) or near):
				continue
			_damage(v, POWER[k] * (1.0 + 0.55 * (int(u["lv"]) - 1)))
			if k == 4:
				v["slow"] = 1.6
			if k == 1:
				v["stop"] = 0.1 if int(v["k"]) == 2 else 0.33
