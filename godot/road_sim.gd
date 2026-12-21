class_name RoadSim
extends RefCounted
## Màn "Lối về Chợ Lá": đi qua chợ, gỡ bẫy tơ, đối thoại, rồi một mình đánh băng nhện và Mụ Tơ Sắt.
## Cốt truyện, luật và số liệu chuyển từ kit của họa sĩ (Loi_Ve_Cho_La_Kit: arena.js; khu chợ theo
## Cho_La_V2_Kit: tranh 2D, đi ngang). Thuần mô
## phỏng, không đụng đồ họa, nên kiểm thử được. Tọa độ theo hệ 1280 x 720; thời gian tính bằng giây.
## Ba chiêu và đòn thường dùng chung bảng với võ đài (DuelSim.SKILLS).
##
## Khác kit: người chơi tự điều khiển Dế Mèn đi qua chợ, tới từng nút tơ, lại chỗ đoàn khách và dẫn
## họ ra khỏi dốc (kit tự đi theo đường định sẵn); máu theo cấp ở hang nhưng không thấp hơn 130 của
## kit; thắng lần đầu được XP (bên ngoài trao); có nút "Về Gốc Đa" để rời màn.

const TIME := 75.0
const START := Vector2(398, 435)
const SPIDERS := [Vector2(609, 359), Vector2(756, 458), Vector2(851, 325)]
const BOSS_AT := Vector2(785, 316)
const KNOTS := [Vector2(592, 388), Vector2(748, 324), Vector2(820, 411)]
## Nhện nhảy ra mất bấy nhiêu giây sau khi tháo nút cuối.
const RUSH_TIME := 0.91
## Mặt đường đi được (vị trí chân) trên tranh dốc dương xỉ.
const SLOPE_FLOOR: Array[Vector2] = [Vector2(80, 345), Vector2(300, 190), Vector2(520, 135), Vector2(700, 120), Vector2(850, 165), Vector2(985, 205), Vector2(1095, 128), Vector2(1200, 70), Vector2(1245, 92), Vector2(1145, 165), Vector2(1092, 235), Vector2(1225, 330), Vector2(1060, 438), Vector2(900, 530), Vector2(750, 610), Vector2(640, 640), Vector2(500, 585), Vector2(380, 522), Vector2(280, 545), Vector2(120, 628), Vector2(25, 692), Vector2(0, 665), Vector2(95, 598), Vector2(255, 498), Vector2(200, 455), Vector2(95, 388)]
## Chợ là con đường thẳng: chân luôn ở MARKET_Y, đi từ MARKET_MIN tới hết mép phải.
const MARKET_Y := 519.0
## Đi quá mép trái chừng này thì sang Cánh đồng (liền mạch như qua mép giữa hai phòng ở làng).
const MARKET_MIN := -70.0
## Từ Cánh đồng sang: vào chợ ở mép trái, đúng chỗ nối tiếp (1350 - 1280).
const MARKET_ENTER := 70.0
const MARKET_EXIT := 1236.0
const MARKET_START := Vector2(134, MARKET_Y)
## Chị Phấn đứng cuối chợ; Dế Mèn tới gần (quá mốc này) rồi chạm vào chị mới nói chuyện được. Giúp chị thì chị mở cổng vào
## dốc nhện; không giúp thì cứ đi tiếp hết chợ, sang thẳng đoạn đuổi bắt (dốc nhện không bắt buộc).
const ASK_AT := 1030.0
const SLOPE_START := Vector2(320, 515)
## Dốc nghiêng: chiều dọc đi chậm hơn ngang chừng này (tốc độ gốc ở Stage.walk_speed).
const SLOPE_SQUASH := 0.75
const WEB_AT := Vector2(710, 377)
## Tới gần mạng tơ trong khoảng này thì thấy bẫy.
const WEB_SIGHT := 270.0
const KNOT_REACH := 95.0
const TALK_REACH := 120.0
## Khoảng cách giữa người đi trước và người theo sau lúc dẫn đoàn.
const GAP := 70.0
## Đoàn khách (theo thứ tự ảnh: bướm, ong, kiến, chị Phấn): chỗ chờ ở dốc và chỗ đứng sau trận.
const WAIT_SPOTS: Array[Vector2] = [Vector2(330, 313), Vector2(249, 346), Vector2(205, 418), Vector2(302, 452)]
const SAFE_SPOTS: Array[Vector2] = [Vector2(175, 405), Vector2(245, 380), Vector2(315, 356), Vector2(385, 334)]
## Người nói của từng trang thoại.
const SPEAKERS := ["boss", "hero", "ant", "spider", "hero", "boss", "lady", "bee"]

## "market", "exit" (ra khỏi chợ sang đuổi bắt), "ask" (đang nhận việc từ chị Phấn), "road", "trap", "rush", "talk", "live", "pause", "free", "cross", "won", "lost".
var mode := "market"
## Đã nhận việc ở chợ: chưa nhận thì chị Phấn chặn đường, tới gần là kể chuyện rồi mới cho lên dốc.
var asked := false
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
var level := 1

var pos := Vector2(215, 542)
var walking := false
## Ở chợ Dế Mèn nhảy tại chỗ (nút nhảy) và ngồi (giữ nút cúi) như ở Làng Dế: ms từ lúc bắt đầu, -1 là không có.
var hop := -1.0
var sit_t := -1.0
## Đang quay mặt sang trái khi đi tự do.
var face_left := false
## Đoàn khách đứng đâu (cùng thứ tự với WAIT_SPOTS).
var followers: Array[Vector2] = WAIT_SPOTS.duplicate()
var _rush_from := START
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
## Đã từng mở đường (bên ngoài điền): ở chợ có nút sang thẳng đoạn đuổi bắt.
var passed := false
## click, knot, scene, talk, fight, swing, hit, hurt, boss, cleared, won, lose, leave, onward (cho
## âm thanh và chuyển màn).
var events: Array[String] = []


static func hp_of(lv: int) -> int:
	return maxi(130, 70 + 10 * lv)


func open(from_x: float = MARKET_START.x) -> void:
	mode = "market"
	timer = 0.0
	knots = [0, 1, 2]
	page = 0
	peace = false
	wave = 1
	t = 0.0
	first_win = false
	pos = Vector2(from_x, MARKET_Y)
	walking = false
	hop = -1.0
	sit_t = -1.0
	face_left = false
	followers = WAIT_SPOTS.duplicate()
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


## Chế độ Dế Mèn đi tự do (không đánh).
func strolling() -> bool:
	return mode in ["market", "road", "trap", "free", "cross"]


## Thứ bàn tay đang với tới: "knot0".."knot2", "report", hoặc "".
func target() -> String:
	if mode == "trap":
		var best := ""
		var best_d := KNOT_REACH
		for i in knots:
			if distance(KNOTS[i]) <= best_d:
				best_d = distance(KNOTS[i])
				best = "knot%d" % i
		return best
	if mode == "free":
		for p in followers:
			if distance(p) <= TALK_REACH:
				return "report"
	return ""


func _untie(i: int) -> void:
	if not knots.has(i):
		return
	if distance(KNOTS[i]) > KNOT_REACH:
		_tell("road_near_knot", 1.4)
		return
	knots.erase(i)
	events.append("knot")
	if knots.is_empty():
		mode = "rush"
		timer = 0.0
		walking = false
		_rush_from = pos


## Nút bấm và chạm: use (bàn tay), knot0..knot2 (chạm vào nút tơ), next, call, dare, skip, pause,
## resume, retry, again, onward, leave, punch, s0..s2.
## Nhận việc xong: mở lối ra khỏi chợ.
func accept() -> void:
	asked = true
	if mode == "ask":
		mode = "market"


func press(k: String) -> void:
	match k:
		"up":
			if mode == "market" and hop < 0.0 and sit_t < 0.0:
				hop = 0.0
		"use":
			var what := target()
			if what.begins_with("knot"):
				_untie(int(what.substr(4)))
			elif what == "report":
				mode = "talk"
				page = 6
				walking = false
				face_left = followers[3].x < pos.x
				events.append("talk")
			elif mode == "trap":
				_tell("road_near_knot", 1.4)
		"knot0", "knot1", "knot2":
			if mode == "trap":
				_untie(int(k.substr(4)))
		"next":
			if mode != "talk" or page == 3:
				return
			events.append("click")
			if page == 5:
				_begin()
			elif page == 7:
				mode = "cross"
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
		"retry":
			if mode == "lost":
				_begin()
		"again":
			if mode == "won":
				open()
				events.append("click")
		"onward":
			# Sang đoạn đuổi bắt: sau khi thắng dốc nhện, hoặc từ chợ bất cứ lúc nào (dốc nhện không bắt buộc).
			if mode == "won" or mode == "market":
				if mode == "market":
					mode = "exit"
					walking = false
				events.append("onward")
		"talk":
			# Chạm vào chị Phấn (hay bấm E): phải tới gần mới nói chuyện được.
			if mode == "market" and not asked:
				if pos.x >= ASK_AT:
					mode = "ask"
					walking = false
					events.append("ask")
				else:
					_tell("road_near_lady", 1.6)
		"leave":
			events.append("leave")
		"enter":
			# Chạm biển Dốc nhện (chỉ có sau khi chị Phấn nhờ): sang dốc.
			if mode == "market" and asked:
				mode = "road"
				pos = SLOPE_START
				walking = false
				events.append("scene")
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
		"market", "road", "trap", "free", "cross":
			if mode == "market":
				_hop_sit(dt, held)
			_stroll(dt, held.get("dir", Vector2.ZERO))
		"rush":
			_rush(dt)
		"live":
			_fight(dt, held)


## Thời gian một cú nhảy (ms), bằng hoạt ảnh nhảy của Làng Dế.
static func hop_ms() -> float:
	var total := 0.0
	for v in (VillageSim.data()["animations"]["jump_right"]["ms"] as Array):
		total += float(v)
	return total


## Nhảy tại chỗ: cao lên theo vòng cung giữa hoạt ảnh, vẫn đi được khi đang nhảy.
func _hop_sit(dt: float, held: Dictionary) -> void:
	if hop >= 0.0:
		hop += dt * 1000.0
		if hop >= hop_ms():
			hop = -1.0
	if held.get("down", false) and hop < 0.0:
		sit_t = maxf(sit_t, 0.0) + dt * 1000.0
	else:
		sit_t = -1.0


## Điểm gần nhất nằm trong đa giác: đi vào mép thì trượt dọc theo mép.
static func keep_inside(p: Vector2, poly: Array[Vector2]) -> Vector2:
	if Geometry2D.is_point_in_polygon(p, PackedVector2Array(poly)):
		return p
	var best := p
	var best_d := INF
	for i in poly.size():
		var q := Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()])
		if p.distance_to(q) < best_d:
			best_d = p.distance_to(q)
			best = q
	return best


## Đi tự do: qua chợ, lại bẫy tơ, lại chỗ đoàn khách, rồi dẫn đoàn ra khỏi dốc.
func _stroll(dt: float, dir: Vector2) -> void:
	t += dt
	# Ở chợ chỉ đi trái phải (đang ngồi thì đứng yên).
	if mode == "market":
		dir = Vector2(signf(dir.x) if absf(dir.x) > 0.15 else 0.0, 0.0)
		if sit_t >= 0.0:
			dir = Vector2.ZERO
	walking = dir != Vector2.ZERO
	if walking:
		var d := dir / maxf(1.0, dir.length())
		if mode == "market":
			pos = Vector2(clampf(pos.x + d.x * Stage.walk_speed(MARKET_Y) * dt, MARKET_MIN, MARKET_EXIT + 8.0), MARKET_Y)
		else:
			pos = keep_inside(pos + d * _slope_speed() * dt, SLOPE_FLOOR)
		if absf(d.x) > 0.15:
			face_left = d.x < 0.0
	match mode:
		"market":
			# Đi hết mép trái chợ thì về Cánh đồng (đi qua lại tự do, không tốn gì).
			if walking and dir.x < 0.0 and pos.x <= MARKET_MIN + 0.5:
				events.append("back")
				return
			# Đi hết mép phải chợ: sang thẳng đoạn đuổi bắt.
			if pos.x >= MARKET_EXIT:
				press("onward")
		"road":
			if distance(WEB_AT) < WEB_SIGHT:
				mode = "trap"
		"cross":
			_follow(dt)
			if pos.x > 1130.0 and pos.y < 170.0:
				mode = "won"
				walking = false
				events.append("won")


## Đoàn khách nối đuôi theo Dế Mèn: chị Phấn đi đầu, rồi cụ Kiến, Ong Mật, Bướm đêm.
func _follow(dt: float) -> void:
	var lead := pos
	for i in [3, 2, 1, 0]:
		var p := followers[i]
		var gap := p.distance_to(lead)
		if gap > GAP:
			followers[i] = keep_inside(p.move_toward(lead, minf(gap - GAP, Stage.walk_speed(p.y) * dt)), SLOPE_FLOOR)
		lead = followers[i]


## Lúc nhện nhảy ra: Dế Mèn lùi về chỗ thủ thế rồi vào đối thoại.
func _rush(dt: float) -> void:
	timer += dt
	t += dt
	pos = _rush_from.lerp(Vector2(479, 435), minf(1.0, timer / RUSH_TIME))
	face_left = false
	if timer < RUSH_TIME:
		return
	mode = "talk"
	page = 0
	events.append("talk")
	enemies.clear()
	for at in [Vector2(595, 342), Vector2(736, 460), Vector2(924, 383)]:
		enemies.append(_enemy(at, 42))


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
	var flipped_from_last := flipped()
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
			followers = SAFE_SPOTS.duplicate()
			face_left = flipped_from_last
			walking = false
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


## Tốc độ đi trên dốc ở chỗ đang đứng: ngang theo cỡ Mèn, dọc dẹt hơn.
func _slope_speed() -> Vector2:
	var v := Stage.walk_speed(pos.y)
	return Vector2(v, v * SLOPE_SQUASH)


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

## Trong trận, Dế Mèn quay về phía đối thủ gần nhất; lúc đi tự do thì quay theo hướng đi.
func flipped() -> bool:
	if not (mode == "live" or mode == "pause" or mode == "lost"):
		return face_left
	var near := nearest()
	return not near.is_empty() and pos.x > (near["pos"] as Vector2).x
