class_name RoadSim
extends RefCounted
## Màn "Lối về Chợ Lá": đi qua chợ, gỡ bẫy tơ, đối thoại, rồi một mình đánh băng nhện và Mụ Tơ Sắt.
## Cốt truyện, luật và số liệu chuyển từ kit của họa sĩ (Loi_Ve_Cho_La_Kit: arena.js). Thuần mô
## phỏng, không đụng đồ họa, nên kiểm thử được. Tọa độ theo hệ 1280 x 720; thời gian tính bằng giây.
## Ba chiêu và đòn thường dùng chung bảng với võ đài (DuelSim.SKILLS).
##
## Khác kit: máu theo cấp ở hang nhưng không thấp hơn 130 của kit, thắng lần đầu được XP (bên ngoài
## trao), và có nút "Về Gốc Đa" để rời màn.

const TIME := 75.0
const START := Vector2(398, 435)
const SPIDERS := [Vector2(609, 359), Vector2(756, 458), Vector2(851, 325)]
const BOSS_AT := Vector2(785, 316)
const KNOTS := [Vector2(592, 388), Vector2(748, 324), Vector2(820, 411)]
## Nhện nhảy ra mất bấy nhiêu giây sau khi tháo nút cuối.
const RUSH_TIME := 0.91
const EXIT_TIME := 2.65
## Người nói của từng trang thoại.
const SPEAKERS := ["boss", "hero", "ant", "spider", "hero", "boss", "lady", "bee"]

## "market", "road", "trap", "rush", "talk", "live", "pause", "free", "cross", "won", "lost".
var mode := "market"
var move := false
var timer := 0.0
var knots: Array[int] = [0, 1, 2]
var page := 0
## Đã gọi dân chợ (bớt một lính) thay vì thách đấu (nộ 50%).
var peace := false
var wave := 1
var t := 0.0
## Đồng hồ chạy cho chuyển động nhỏ (người đi chợ nhún, nút tơ phập phồng).
var elapsed := 0.0
var clock := TIME
var exit_time := 0.0
var level := 1

var pos := Vector2(215, 542)
var walking := false
var hp := 1
var hp_max := 1
var charge := 0
var energy := 100.0
var cd: Array[float] = [0.0, 0.0, 0.0, 0.0]
var action := -1
var action_ms := 0.0
var combo := 0
var guard := false
var slow_until := 0.0
## Đối thủ: {pos, hp, max, boss, wait, hurt, zone}; zone rỗng hoặc {pos, r, age}.
var enemies: Array[Dictionary] = []
## Chữ sát thương đang bay: {pos, t, n, foe}.
var fx: Array[Dictionary] = []
var msg := ""
var msg_until := 0.0
## Vừa thắng lần đầu (bên ngoài điền) để bảng kết quả ghi XP thưởng.
var first_win := false
## click, fight, swing, hit, hurt, boss, cleared, won, lose, leave (cho âm thanh và chuyển màn).
var events: Array[String] = []


static func hp_of(lv: int) -> int:
	return maxi(130, 70 + 10 * lv)


func open() -> void:
	mode = "market"
	move = false
	timer = 0.0
	knots = [0, 1, 2]
	page = 0
	peace = false
	wave = 1
	t = 0.0
	first_win = false
	pos = Vector2(215, 542)
	walking = false
	enemies.clear()
	fx.clear()
	_reset_hero()


func _reset_hero() -> void:
	hp_max = hp_of(level)
	hp = hp_max
	charge = 0
	energy = 100.0
	cd = [0.0, 0.0, 0.0, 0.0]
	action = -1
	action_ms = 0.0
	combo = 0
	guard = false
	walking = false
	slow_until = 0.0
	msg_until = 0.0
	clock = TIME
	wave = 1
	exit_time = 0.0
	fx.clear()


func _enemy(at: Vector2, life: int, boss: bool = false) -> Dictionary:
	return {"pos": at, "hp": life, "max": life, "boss": boss, "wait": 0.0, "hurt": 0.0, "zone": {}}


func _begin() -> void:
	_reset_hero()
	pos = START
	enemies.clear()
	for at in SPIDERS:
		enemies.append(_enemy(at, 42))
	charge = 0 if peace else 50
	if peace:
		enemies.pop_back()
	mode = "live"
	events.append("fight")


## Đối thủ gần Dế Mèn nhất (khoảng cách dẹt theo phối cảnh); rỗng nếu đã hết.
func nearest() -> Dictionary:
	var best := {}
	for u in enemies:
		if best.is_empty() or distance(u["pos"]) < distance(best["pos"]):
			best = u
	return best


func distance(p: Vector2) -> float:
	return Vector2(pos.x - p.x, (pos.y - p.y) * 1.45).length()


## Nút bấm và chạm: go, knot0..knot2, knot (phím: nút tơ còn lại đầu tiên), next, call, dare, skip,
## pause, resume, report, retry, again, leave, punch, s0..s2.
func press(k: String) -> void:
	match k:
		"go":
			if (mode == "market" or mode == "road") and not move:
				move = true
				timer = 0.0
				events.append("click")
		"knot", "knot0", "knot1", "knot2":
			if mode != "trap":
				return
			var i := int(k.substr(4)) if k != "knot" else knots[0]
			if not knots.has(i):
				return
			knots.erase(i)
			events.append("click")
			if knots.is_empty():
				mode = "rush"
				timer = 0.0
		"next":
			if mode != "talk" or page == 3:
				return
			events.append("click")
			if page == 5:
				_begin()
			elif page == 7:
				mode = "cross"
				exit_time = 0.0
			else:
				page += 1
		"call", "dare":
			if mode == "talk" and page == 3:
				peace = k == "call"
				page = 4
				events.append("click")
		"skip":
			if mode == "talk" and page < 4:
				peace = true
				_begin()
		"pause":
			if mode == "live":
				mode = "pause"
				events.append("click")
		"resume":
			if mode == "pause":
				mode = "live"
				events.append("click")
		"report":
			if mode == "free":
				mode = "talk"
				page = 6
				events.append("click")
		"retry":
			if mode == "lost":
				_begin()
		"again":
			if mode == "won":
				open()
				events.append("click")
		"leave":
			events.append("leave")
		"s0", "s1", "s2":
			cast(int(k[1]))
		"punch":
			cast(3)


func _tell(key: String, secs: float) -> void:
	msg = key
	msg_until = t + secs


func cast(i: int) -> void:
	if mode != "live" or action >= 0 or guard or cd[i] > 0.0:
		return
	if i == 2 and charge < 100:
		_tell("duel_need_energy", 1.0)
		return
	if i == 2:
		charge = 0
	action = i
	action_ms = 0.0
	cd[i] = float(DuelSim.SKILLS[i]["cd"])
	if i == 3:
		combo += 1
	events.append("swing")


## u rỗng là Dế Mèn trúng đòn.
func _hit(u: Dictionary, n: int) -> void:
	var at := pos
	if u.is_empty():
		if guard:
			n = ceili(n * 0.2 - 0.0001)
		hp = maxi(0, hp - n)
		events.append("hurt")
	else:
		at = u["pos"]
		u["hp"] = maxi(0, int(u["hp"]) - n)
		u["hurt"] = t + 0.14
		if action != 2:
			charge = mini(100, charge + 20)
		events.append("hit")
	fx.append({"pos": at + Vector2(0, -101), "t": t, "n": n, "foe": not u.is_empty()})


func _limit(p: Vector2) -> Vector2:
	var y := clampf(p.y, 288.0, 516.0)
	var pad := 198.0 + absf(y - 366.0) * 1.39
	return Vector2(clampf(p.x, pad, minf(1280.0 - pad, 964.0)), y)


## Một bước mô phỏng. held: dir (Vector2 từ cần hoặc phím), punch, guard.
func step(dt: float, held: Dictionary) -> void:
	events.clear()
	elapsed += dt
	match mode:
		"market", "road", "trap", "rush":
			_advance(dt)
		"cross":
			t += dt
			exit_time += dt
			if exit_time >= EXIT_TIME:
				mode = "won"
				events.append("won")
		"live":
			_fight(dt, held)


## Đoạn đi theo đường định sẵn và lúc nhện nhảy ra.
func _advance(dt: float) -> void:
	timer += dt
	t += dt
	if mode == "rush" and timer >= RUSH_TIME:
		mode = "talk"
		page = 0
		enemies.clear()
		for at in [Vector2(595, 342), Vector2(736, 460), Vector2(924, 383)]:
			enemies.append(_enemy(at, 42))
		return
	if not move:
		return
	var market := mode == "market"
	var a := minf(1.0, timer / (3.6 if market else 1.35))
	walking = true
	pos = Vector2(215, 542).lerp(Vector2(1121, 195), a) if market else Vector2(174, 608).lerp(Vector2(479, 435), a)
	if a >= 1.0:
		walking = false
		move = false
		timer = 0.0
		if market:
			mode = "road"
			pos = Vector2(174, 608)
		else:
			mode = "trap"


func _fight(dt: float, held: Dictionary) -> void:
	clock = maxf(0.0, clock - dt)
	t += dt
	for i in 4:
		cd[i] = maxf(0.0, cd[i] - dt)
	while not fx.is_empty() and t - float(fx[0]["t"]) >= 0.6:
		fx.pop_front()
	var hold_guard: bool = held.get("guard", false)
	guard = hold_guard and energy > 0.0 and action < 0
	energy = clampf(energy + dt * (-32.0 if guard else (0.0 if hold_guard else 22.0)), 0.0, 100.0)
	if held.get("punch", false):
		cast(3)
	_move_hero(dt, held.get("dir", Vector2.ZERO))
	if action >= 0:
		_step_action(dt)
	var left: Array[Dictionary] = []
	for u in enemies:
		if int(u["hp"]) > 0:
			left.append(u)
	enemies = left
	if enemies.is_empty():
		if wave == 1:
			wave = 2
			enemies.append(_enemy(BOSS_AT, 155, true))
			_tell("road_boss_in", 1.4)
			events.append("boss")
		else:
			mode = "free"
			action = -1
			guard = false
			slow_until = 0.0
			fx.clear()
			events.append("cleared")
			return
	_step_enemies(dt)
	if clock <= 0.0 or hp <= 0:
		mode = "lost"
		action = -1
		guard = false
		events.append("lose")


func _move_hero(dt: float, dir: Vector2) -> void:
	walking = action < 0 and dir != Vector2.ZERO
	if not walking:
		return
	var d := dir / maxf(1.0, dir.length())
	if t < slow_until:
		d *= 0.4
	pos = _limit(pos + d * dt * (Vector2(125, 93) if guard else Vector2(329, 245)))


func _step_action(dt: float) -> void:
	var a: Dictionary = DuelSim.SKILLS[action]
	var last := action_ms
	action_ms += dt * 1000.0
	# Lướt Gió: lao tới đối thủ gần nhất trước khi trúng.
	var near := nearest()
	if action == 0 and action_ms <= 360.0 and not near.is_empty() and distance(near["pos"]) > 128.0:
		var to: Vector2 = near["pos"]
		pos = _limit(pos + (to - pos) * minf(1.0, dt * 825.0 / distance(to)))
	var hits: Array = a["hits"]
	for j in hits.size():
		var at: float = hits[j]
		if last < at and action_ms >= at:
			for u in enemies:
				if distance(u["pos"]) <= float(a["range"]):
					_hit(u, roundi(100.0 * float((a["damage"] as Array)[j])))
	if action_ms >= float(a["total"]):
		action = -1


func _step_enemies(dt: float) -> void:
	for i in enemies.size():
		var u := enemies[i]
		var boss: bool = u["boss"]
		u["wait"] = float(u["wait"]) - dt
		var z: Dictionary = u["zone"]
		if not z.is_empty():
			z["age"] = float(z["age"]) + dt / (0.92 if boss else 0.78)
			if float(z["age"]) >= 1.0:
				var c: Vector2 = z["pos"]
				if distance(c) <= float(z["r"]):
					var guarded := guard
					_hit({}, 20 if boss else 9)
					if boss and not guarded:
						slow_until = t + 1.3
				u["zone"] = {}
				u["wait"] = 0.85 if boss else 1.25 + i * 0.19
			continue
		var at: Vector2 = u["pos"]
		var d := distance(at)
		if d > 117.0:
			at += (pos - at) * (dt * (160.0 if boss else 144.0) / d)
		if d < (334.0 if boss else 148.0) and float(u["wait"]) <= 0.0:
			u["zone"] = {"pos": pos, "r": 131.0 if boss else 88.0, "age": 0.0}
		# Nhện không chồng lên nhau.
		for v in enemies:
			if is_same(u, v):
				continue
			var other: Vector2 = v["pos"]
			if Vector2(at.x - other.x, (at.y - other.y) * 1.5).length() < 118.0:
				at.y += (1.0 if at.y - other.y >= 0.0 else -1.0) * dt * 55.0
				at.x += (1.0 if at.x - other.x >= 0.0 else -1.0) * dt * 36.0
		u["pos"] = _limit(at)


# ---------------------------------------------------------------- tạo dáng để vẽ

## Dế Mèn quay sang trái khi đối thủ gần nhất ở bên trái.
func flipped() -> bool:
	var near := nearest()
	return (mode == "live" or mode == "pause" or mode == "lost") and not near.is_empty() and pos.x > (near["pos"] as Vector2).x
