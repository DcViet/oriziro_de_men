class_name DuelSim
extends RefCounted
## Võ đài Gốc Đa: Dế Mèn đấu 1 chọi 1, đi tự do trên sân, đánh, đỡ, dùng ba chiêu và né vùng đỏ.
## Luật và số liệu chuyển từ kit của họa sĩ (De_Men_1v1_Kit: arena.js, skills.js). Thuần mô phỏng,
## không đụng đồ họa, nên kiểm thử được. Tọa độ theo hệ 1280 x 720; thời gian tính bằng giây, riêng
## `action_ms` và nhịp chiêu tính bằng mili giây.
##
## Khác kit: máu của Dế Mèn theo cấp ở hang (cấp 5 đúng bằng 120 của kit), thưởng do HomeSim nhận
## (xem `earn`) và có nút "Rời sân" để về chỗ vừa gặp đối thủ ngoài hang.

const LEVELS := [3, 5, 7, 10]
const VITAL := [85, 110, 135, 160]
const TIME := 60.0
const START_HERO := Vector2(437, 439)
const START_FOE := Vector2(843, 439)
## Thời gian vùng đỏ báo trước khi đòn của đối thủ giáng xuống.
const WARN := 0.68
## Ba chiêu rồi tới đòn thường (chỉ số 3). poses: "p" đấm, "k" đá, "j" nhảy, "s" ngồi, "w" đi.
const SKILLS := [
	{"key": "Q", "id": "wind", "cd": 3.0, "total": 720.0, "range": 185.0, "hits": [360.0], "damage": [0.22], "frames": 12,
		"poses": "p0 p1 j0 w0 w2 p2 p3 p3 p3 p4 p5 p0"},
	{"key": "E", "id": "wave", "cd": 5.0, "total": 960.0, "range": 269.0, "hits": [480.0], "damage": [0.29], "frames": 16,
		"poses": "p0 s2 j0 j1 j2 k1 k2 k3 k3 k3 k4 j3 j4 j5 s2 p0"},
	{"key": "R", "id": "storm", "cd": 0.0, "total": 1680.0, "range": 315.0, "hits": [600.0, 900.0, 1260.0], "damage": [0.12, 0.14, 0.26], "frames": 28,
		"poses": "p0 p1 s2 j0 s4 j0 j1 j2 p1 p2 p3 p4 k1 k2 k3 k3 k4 j3 j2 j4 j4 j5 j5 j5 s3 s2 p5 p0"},
	{"key": "J", "id": "punch", "cd": 0.43, "total": 420.0, "range": 171.0, "hits": [208.0], "damage": [0.11], "frames": 0, "poses": ""},
]

## "ready" đứng ở sân, "pick" chọn đối thủ, "help" cách chơi, "fight" đang đấu, "pause", "result".
var page := "ready"
var sel := 0
var level := 1
## Đã thắng đối thủ nào (huy hiệu). Do bên ngoài nạp từ file lưu.
var won: Array[bool] = [false, false, false, false]

var t := 0.0
var clock := TIME
var pos := START_HERO
var foe := START_FOE
var hp := 1
var hp_max := 1
var ehp := 1
var ehp_max := 1
## Nộ (0..100) cho chiêu cuối và thể lực (0..100) để đỡ đòn.
var charge := 0
var energy := 100.0
var cd: Array[float] = [0.0, 0.0, 0.0, 0.0]
## Đòn đang ra: chỉ số trong SKILLS, -1 là không.
var action := -1
var action_ms := 0.0
var combo := 0
var guard := false
var walking := false
var foe_walking := false
var hurt_until := 0.0
var foe_hurt_until := 0.0
## Vùng đỏ của đối thủ: {pos, r, age, done}; rỗng là chưa ra đòn.
var zone := {}
var delay := 1.0
var shield := 0.0
## Chữ sát thương đang bay: {pos, t, n, foe}.
var fx: Array[Dictionary] = []
var won_fight := false
var msg := ""
var msg_until := 0.0
## Thưởng của trận vừa xong: [cỏ, sương, thắng lần đầu].
var earn: Array = [0, 0, false]
## Kho sau khi nhận thưởng: cỏ, sương, sức chứa, phần thực nhận (do bên ngoài điền).
var stock := {"grass": 0, "dew": 0, "cap": 0, "got_grass": 0, "got_dew": 0}
## Cỏ, sương đang có trong kho ([cỏ, sương]); bên ngoài nạp lại mỗi khung hình. Mặc định dư dả cho kiểm thử.
var have: Array = [999, 999]
## Chi phí trận vừa vào ([cỏ, sương]) để bên ngoài trừ khỏi kho khi nhận sự kiện "fight".
var paid: Array = [0, 0]
## Thiếu gì khi bấm vào trận ("grass", "dew", "both") và thời gian còn hiện báo.
var warn := ""
var warn_left := 0.0
## Hồi sức sau khi thua, bên ngoài điền mỗi khung hình: can (còn hồi được), goal, cap, left (-1 chưa chờ, 0 đủ giờ, còn lại là giây).
var recover := {"can": false, "goal": 0, "cap": 0, "left": -1.0}
## click, fight, lack, swing, hit, hurt, win, lose, home, ad, wait (cho âm thanh và chuyển màn).
var events: Array[String] = []


static func hp_of(lv: int) -> int:
	return 70 + 10 * lv


## Thưởng khi thắng đối thủ i: [cỏ, sương].
static func loot(i: int) -> Array:
	return [3 + i * 2, 2 + i * 2]


static func difficulty_of(i: int, lv: int) -> String:
	var diff: int = int(LEVELS[i]) - lv
	if diff < 0:
		return "duel_easy"
	if diff <= 1:
		return "duel_fair"
	if diff <= 3:
		return "duel_hard"
	return "duel_vhard"


## Vào võ đài với đối thủ vừa gặp; không chỉ định thì chọn đối thủ đầu tiên chưa thắng.
func open_arena(rival: int = -1) -> void:
	var first := won.find(false) if rival < 0 else rival
	if first >= 0:
		sel = first
	_reset("ready")


func _reset(p: String) -> void:
	page = p
	t = 0.0
	clock = TIME
	pos = START_HERO
	foe = START_FOE
	hp_max = hp_of(level)
	hp = hp_max
	ehp_max = VITAL[sel]
	ehp = ehp_max
	charge = 0
	energy = 100.0
	cd = [0.0, 0.0, 0.0, 0.0]
	action = -1
	action_ms = 0.0
	combo = 0
	guard = false
	walking = false
	foe_walking = false
	hurt_until = 0.0
	foe_hurt_until = 0.0
	zone = {}
	delay = 1.0
	shield = 0.0
	fx.clear()
	won_fight = false
	msg_until = 0.0


func dist() -> float:
	return Vector2(foe.x - pos.x, (foe.y - pos.y) * 1.45).length()


func tell(key: String, secs: float = 1.0) -> void:
	msg = key
	msg_until = t + secs


## Nút bấm: ready, pick, help, start, pause, resume, home, r0..r3, s0..s2, punch.
func press(k: String) -> void:
	match k:
		"r0", "r1", "r2", "r3":
			if page == "pick":
				sel = int(k[1])
				_reset("ready")
				events.append("click")
		"ready", "pick", "help":
			_reset(k)
			events.append("click")
		"start":
			# Mỗi trận tốn cỏ, sương trả trước (xem HomeSim.duel_cost). Thiếu thì ở lại sân, không vào trận.
			var c := HomeSim.duel_cost(sel)
			var short_g := int(have[0]) < int(c[0])
			var short_d := int(have[1]) < int(c[1])
			if short_g or short_d:
				warn = "both" if short_g and short_d else ("grass" if short_g else "dew")
				warn_left = 3.0
				events.append("lack")
				return
			have = [int(have[0]) - int(c[0]), int(have[1]) - int(c[1])]
			warn = ""
			paid = c
			_reset("fight")
			events.append("fight")
		"ad", "wait":
			# Hồi sức: bên ngoài xử lý (quảng cáo, đồng hồ chờ), ở đây chỉ báo sự kiện.
			if bool(recover["can"]) and page in ["result", "ready"]:
				events.append(k)
		"pause":
			if page == "fight":
				page = "pause"
				events.append("click")
		"resume":
			if page == "pause":
				page = "fight"
				events.append("click")
		"home":
			page = "ready"
			events.append("home")
		"s0", "s1", "s2":
			cast(int(k[1]))
		"punch":
			cast(3)


func cast(i: int) -> void:
	if page != "fight" or action >= 0 or guard or cd[i] > 0.0:
		return
	if i == 2 and charge < 100:
		tell("duel_need_energy")
		return
	if i == 2:
		charge = 0
	action = i
	action_ms = 0.0
	cd[i] = float(SKILLS[i]["cd"])
	if i == 3:
		combo += 1
	events.append("swing")


func _hit(on_foe: bool, amount: float) -> void:
	var k := 1.0
	if on_foe and shield > 0.0:
		k = 0.33
	elif not on_foe and guard:
		k = 0.22
	var n := ceili(amount * k - 0.0001)
	if on_foe:
		ehp = maxi(0, ehp - n)
		foe_hurt_until = t + 0.145
		if action != 2:
			charge = mini(100, charge + 25)
		events.append("hit")
	else:
		hp = maxi(0, hp - n)
		hurt_until = t + 0.145
		events.append("hurt")
	var at := foe if on_foe else pos
	fx.append({"pos": at + Vector2(0, -125), "t": t, "n": n, "foe": on_foe})


func _finish() -> void:
	won_fight = ehp <= 0
	var first := won_fight and not won[sel]
	earn = [loot(sel)[0], loot(sel)[1], first] if won_fight else [0, 0, false]
	if first:
		won[sel] = true
	page = "result"
	zone = {}
	action = -1
	guard = false
	fx.clear()
	events.append("win" if won_fight else "lose")


func result_key() -> String:
	if won_fight:
		return "duel_r_win"
	return "duel_r_time" if clock <= 0.0 else "duel_r_lose"


func _limit(p: Vector2) -> Vector2:
	var y := clampf(p.y, 370.0, 534.0)
	var margin := 185.0 + maxf(0.0, y - 380.0) * 1.04
	return Vector2(clampf(p.x, margin, minf(1000.0, 1280.0 - margin)), y)


## Một bước mô phỏng. held: dir (Vector2 từ cần hoặc phím), punch, guard.
func step(dt: float, held: Dictionary) -> void:
	events.clear()
	warn_left = maxf(0.0, warn_left - dt)
	if page == "ready":
		t += dt
	if page != "fight":
		return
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
	if ehp <= 0:
		_finish()
		return
	_step_foe(dt)
	if hp <= 0 or clock <= 0.0:
		_finish()


func _move_hero(dt: float, dir: Vector2) -> void:
	walking = action < 0 and dir != Vector2.ZERO
	if not walking:
		return
	var d := dir / maxf(1.0, dir.length())
	pos = _limit(pos + d * dt * (Vector2(125, 93) if guard else Vector2(329, 245)))


func _step_action(dt: float) -> void:
	var a: Dictionary = SKILLS[action]
	var last := action_ms
	action_ms += dt * 1000.0
	# Lướt Gió: lao tới trước khi trúng.
	if action == 0 and action_ms <= 360.0 and dist() > 128.0:
		pos = _limit(pos + (foe - pos) * minf(1.0, dt * 825.0 / dist()))
	var hits: Array = a["hits"]
	for j in hits.size():
		var at: float = hits[j]
		if last < at and action_ms >= at and dist() <= float(a["range"]):
			_hit(true, 100.0 * float((a["damage"] as Array)[j]))
	if action_ms >= float(a["total"]):
		action = -1


func _step_foe(dt: float) -> void:
	delay -= dt
	shield = maxf(0.0, shield - dt)
	foe_walking = false
	if not zone.is_empty():
		zone["age"] = float(zone["age"]) + dt
		if float(zone["age"]) >= WARN and not bool(zone["done"]):
			zone["done"] = true
			var c: Vector2 = zone["pos"]
			if Vector2(pos.x - c.x, (pos.y - c.y) * 1.45).length() <= float(zone["r"]):
				_hit(false, 14.0 + float(sel) * 5.0)
		if float(zone["age"]) >= 1.0:
			zone = {}
			delay = 1.5 - float(sel) * 0.18
			shield = 0.36
	elif dist() > 142.0:
		foe_walking = true
		foe = _limit(foe + (pos - foe) * (dt * (133.0 + float(sel) * 23.0) / dist()))
	elif delay <= 0.0:
		zone = {"pos": pos, "r": 99.0 + float(sel) * 8.0, "age": 0.0, "done": false}
	# Hai bên không đứng chồng lên nhau.
	var d := dist()
	if d < 96.0:
		var dd := d if d > 0.0 else 1.0
		var gap := foe.x - pos.x
		foe.x += (gap if gap != 0.0 else 1.0) / dd * (96.0 - dd) * 0.5
		gap = pos.x - foe.x
		pos.x += (gap if gap != 0.0 else -1.0) / dd * (96.0 - dd) * 0.5
		foe = _limit(foe)
		pos = _limit(pos)


# ---------------------------------------------------------------- tạo dáng để vẽ

## Cả hai quay mặt vào nhau: đúng khi Dế Mèn đứng bên phải đối thủ.
func flipped() -> bool:
	return pos.x > foe.x


## Khung trong bảng 4 x 3 của đối thủ.
func foe_frame() -> int:
	if won_fight and page == "result":
		return 10
	if foe_hurt_until > t:
		return 9
	if shield > 0.0:
		return 8
	if not zone.is_empty():
		var age: float = zone["age"]
		if age < 0.38:
			return 4
		if age < WARN:
			return 5
		return 6 if age < 0.82 else 7
	if foe_walking:
		return [2, 3, 1, 0][int(floor(t * 9.0)) % 4]
	return 1 if sin(t * 4.0) > 0.4 else 0


## Dáng của Dế Mèn khi không tung chiêu: [bảng, khung].
func hero_pose() -> Array:
	return stance(guard, action, action_ms, combo, walking, t)


static func stance(guarding: bool, act: int, act_ms: float, punches: int, moving: bool, now: float) -> Array:
	if guarding:
		return ["sit_right", 4]
	if act == 3:
		return ["kick_right" if punches % 2 == 0 else "punch_right", mini(5, int(floor(act_ms / 70.0)))]
	if moving:
		return ["walk_right", int(floor(now * 12.0)) % 6]
	return ["punch_right", 0]


## Dáng của Dế Mèn khi đang tung chiêu 0..2: [bảng, khung, độ nhảy lên (px của kit)].
func skill_pose() -> Array:
	return pose_of(action, action_ms)


static func pose_of(act: int, act_ms: float) -> Array:
	var d: Dictionary = SKILLS[act]
	var u := clampf(act_ms / float(d["total"]), 0.0, 0.99999)
	var poses := String(d["poses"]).split(" ")
	var tok: String = poses[mini(int(floor(u * float(d["frames"]))), poses.size() - 1)]
	var sheet: String = {"p": "punch", "k": "kick", "j": "jump", "s": "sit", "w": "walk"}[tok[0]]
	var lift := 0.0
	if act == 1:
		lift = maxf(0.0, 1.0 - pow((u - 0.506) / 0.30, 2.0)) * 95.0
	elif act == 2:
		lift = maxf(0.0, 1.0 - pow((u - 0.477) / 0.253, 2.0)) * 104.0
	return ["%s_right" % sheet, int(tok.substr(1)), lift]
