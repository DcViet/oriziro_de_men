class_name DuelSim
extends RefCounted
## Dế Mèn giao đấu 1 chọi 1: chọn một trong bốn đối thủ, đứng đối mặt, đấm, đá, đỡ đòn, dùng ba
## chiêu (Q, W, R) rồi nhận thưởng. Luật và số liệu theo bản mẫu của họa sĩ (De_Men_Doi_Thu/game):
## đối thủ báo đòn trước 0,48 giây, đỡ đòn chỉ còn 2,5% sát thương. Thuần mô phỏng, không đụng đồ
## họa, nên kiểm thử được. Tọa độ theo hệ 1280 x 720; thời gian tính bằng giây trừ `age` (mili giây).
##
## Khác bản mẫu: không có thang no, khát; sức mạnh của Dế Mèn tính từ cấp ở hang, và thưởng (cỏ,
## sương, XP) do HomeSim nhận (xem `earn`).

const POWER := [72, 100, 137, 182]
const LEVELS := [3, 5, 7, 10]
## Thưởng khi thắng: [cỏ, sương].
const LOOT := [[3, 2], [5, 3], [7, 5], [10, 8]]
const TIME := 30.0
const WARN := 0.48
const PUNCH_T := 0.46
const FLOOR_Y := 490.0
## Ba chiêu. poses: "p" đấm, "k" đá, "j" nhảy, "s" ngồi, "w" đi, kèm số khung trong bảng 3 x 2.
const SKILLS := [
	{"key": "Q", "id": "wind", "cd": 3.0, "total": 720.0, "reach": 215.0, "hits": [360.0], "damage": [0.22], "dist": 265.0, "ramp": 235.0,
		"poses": "p0 p1 j0 w0 w2 p2 p3 p3 p3 p4 p5 p0"},
	{"key": "W", "id": "wave", "cd": 5.0, "total": 960.0, "reach": 297.0, "hits": [480.0], "damage": [0.29], "dist": 100.0, "ramp": 350.0,
		"poses": "p0 s2 j0 j1 j2 k1 k2 k3 k3 k3 k4 j3 j4 j5 s2 p0"},
	{"key": "R", "id": "storm", "cd": 0.0, "total": 1680.0, "reach": 345.0, "hits": [600.0, 900.0, 1260.0], "damage": [0.12, 0.14, 0.26], "dist": 185.0, "ramp": 440.0,
		"poses": "p0 p1 s2 j0 s4 j0 j1 j2 p1 p2 p3 p4 k1 k2 k3 k3 k4 j3 j2 j4 j4 j5 j5 j5 s3 s2 p5 p0"},
]
## Hoạt ảnh của đối thủ: khung, thời lượng (ms), lặp.
const CLIPS := {
	"idle": {"frames": [0, 1], "ms": [620, 390]},
	"walk": {"frames": [2, 3, 1, 0], "ms": [130, 105, 90, 90]},
	"victory": {"frames": [0, 4, 11, 0, 11], "ms": [110, 175, 520, 145, 620]},
}

## "pick" chọn đối thủ, "fight" đang đấu, "result" kết quả.
var page := "pick"
var sel := 1
var practice := false
var level := 1
## Đã thắng đối thủ nào (huy hiệu). Do bên ngoài nạp từ file lưu.
var won: Array[bool] = [false, false, false, false]
var t := 0.0
var player := 375.0
var enemy := 900.0
var hp := 1
var ehp := 1
var energy := 0
var cd: Array[float] = [0.0, 0.0, 0.0]
## Chiêu đang tung (-1: không), thời gian đã tung (ms), chỗ đứng lúc bắt đầu.
var sp := -1
var age := 0.0
var origin := 0.0
var atk := ""
var strike := 0.0
var hit := 0.0
var recoil := 0.0
var delay := 0.0
var next := 0.0
var secs := TIME
var moving := 0
## "win", "lose" hoặc "time".
var summary := ""
## Thưởng của trận vừa xong: [cỏ, sương, thắng lần đầu].
var earn: Array = [0, 0, false]
var msg := ""
var msg_until := 0.0
## pick, fight, result, home, win, lose, hit, swing, special, level (cho âm thanh và hiệu ứng).
var events: Array[String] = []


func my_power() -> int:
	return 30 + 24 * level


func open_pick() -> void:
	page = "pick"
	practice = false


func tell(key: String) -> void:
	msg = key
	msg_until = t + 2.0


func press(k: String) -> void:
	if k.begins_with("r") and k.length() == 2 and k[1] >= "0" and k[1] <= "3" and page == "pick":
		sel = int(k[1])
		events.append("click")
		return
	match k:
		"home":
			events.append("home")
		"pick", "leave":
			practice = false
			page = "pick"
			events.append("click")
		"swap":
			if practice and page == "fight":
				sel = (sel + 1) % 4
				ehp = POWER[sel]
				sp = -1
				recoil = 0.0
				player = 440.0
				enemy = 780.0
		"fight":
			_begin(false)
		"practice":
			_begin(true)
		"s0", "s1", "s2":
			if page == "fight":
				special(int(k[1]))
		"punch", "kick":
			if page == "fight" and sp < 0 and delay <= 0.0 and strike <= 0.0 and not _guarding_key:
				atk = k
				strike = PUNCH_T
				events.append("swing")


## Nút Đỡ đòn đang giữ (do bên ngoài đặt trước khi gọi press/step).
var _guarding_key := false


func _begin(is_practice: bool) -> void:
	practice = is_practice
	page = "fight"
	energy = 100 if practice else 0
	sp = -1
	delay = 0.0
	recoil = 0.0
	cd = [0.0, 0.0, 0.0]
	player = 375.0
	enemy = 900.0
	hp = my_power()
	ehp = POWER[sel]
	next = t + 2.0
	secs = TIME
	strike = 0.0
	hit = 0.0
	moving = 0
	if practice:
		player = 440.0
		enemy = 780.0
	events.append("fight")


func special(i: int) -> void:
	if sp >= 0 or strike > 0.0 or cd[i] > 0.0 or delay > 0.0:
		return
	if i == 2 and energy < 100:
		tell("duel_need_energy")
		return
	sp = i
	age = 0.0
	origin = player
	cd[i] = 0.0 if practice else float(SKILLS[i]["cd"])
	if i == 2 and not practice:
		energy = 0
	events.append("special")


func connect_hit(dmg: float, e: int) -> void:
	ehp = maxi(0, ehp - int(round(float(my_power()) * dmg)))
	energy = mini(100, energy + e)
	recoil = 0.18
	events.append("hit")
	if ehp == 0:
		if practice:
			ehp = POWER[sel]
		else:
			delay = 0.6


func guarding(held: Dictionary) -> bool:
	return bool(held.get("guard", false)) and sp < 0 and strike <= 0.0


func finish(win: bool) -> void:
	var first := win and not won[sel]
	summary = "win" if win else ("lose" if hp <= 0 else "time")
	earn = [LOOT[sel][0], LOOT[sel][1], first] if win else [0, 0, false]
	if first:
		won[sel] = true
	page = "result"
	events.append("win" if win else "lose")


func _clamp(v: float, lo: float, hi: float) -> float:
	return maxf(lo, minf(v, hi))


## Một bước mô phỏng. held: left, right, guard.
func step(dt: float, held: Dictionary) -> void:
	events.clear()
	t += dt
	_guarding_key = bool(held.get("guard", false))
	if page != "fight":
		return
	if not practice and ehp > 0 and delay <= 0.0:
		secs -= dt
		if secs <= 0.0:
			finish(false)
			return
	recoil = maxf(0.0, recoil - dt)
	if delay > 0.0:
		delay -= dt
		if delay <= 0.0 and sp < 0:
			finish(true)
			return
	if ehp == 0 and sp < 0 and delay <= 0.0:
		finish(true)
		return
	for i in 3:
		cd[i] = maxf(0.0, cd[i] - dt)
	if sp >= 0:
		var a: Dictionary = SKILLS[sp]
		var old := age
		age += dt * 1000.0
		var u := _clamp((age - 100.0) / float(a["ramp"]), 0.0, 1.0)
		player = minf(enemy - 147.0, origin + float(a["dist"]) * u * u * (3.0 - 2.0 * u))
		var hits: Array = a["hits"]
		for i in hits.size():
			var at: float = hits[i]
			if old < at and age >= at and ehp > 0 and enemy - player <= float(a["reach"]):
				connect_hit(float((a["damage"] as Array)[i]), 0 if sp == 2 else 30)
		if age >= float(a["total"]):
			if ehp == 0:
				finish(true)
				return
			sp = -1
			if practice:
				player = 440.0
				enemy = 780.0
				ehp = POWER[sel]
	moving = 0 if sp >= 0 else int(held.get("right", false)) - int(held.get("left", false))
	player = _clamp(player + float(moving) * dt * 360.0, 112.0, enemy - 138.0)
	if not practice:
		var pull := -1.0 if enemy - player > 174.0 else 0.0
		enemy = _clamp(enemy + pull * dt * (105.0 + float(POWER[sel]) * 0.55), player + 138.0, 1150.0)
	if strike > 0.23 and strike - dt <= 0.23 and enemy - player <= (246.0 if atk == "kick" else 206.0):
		connect_hit(0.14 if atk == "kick" else 0.16, 25)
		enemy = minf(1115.0, enemy + 19.0)
	strike -= dt
	hit -= dt
	if not practice and ehp > 0 and t >= next:
		var shielded := sp == 2 or (sp == 1 and age > 270.0 and age < 680.0)
		if not shielded and enemy - player < 265.0:
			hit = 0.22
			var k := 0.025 if guarding(held) else 0.21
			hp = maxi(0, hp - int(round(float(POWER[sel]) * k)))
			events.append("hurt")
		next = t + 1.75 - float(POWER[sel]) * 0.003
		if hp == 0:
			finish(false)


# ---------------------------------------------------------------- tạo dáng để vẽ

## Khung hình của một đoạn hoạt ảnh của đối thủ sau `ms` mili giây.
static func clip_frame(key: String, ms: float) -> int:
	var c: Dictionary = CLIPS[key]
	var arr: Array = c["ms"]
	var total := 0.0
	for m in arr:
		total += float(m)
	var at := fposmod(ms, total)
	var n := 0
	while n < arr.size() - 1 and at >= float(arr[n]):
		at -= float(arr[n])
		n += 1
	return int((c["frames"] as Array)[n])


## Khung của đối thủ: [khung, dịch ngang, dịch dọc] để vẽ ở (enemy, FLOOR_Y).
func rival_pose() -> Array:
	var warn := next - t
	var f := 0
	if ehp == 0:
		f = 10
	elif recoil > 0.0:
		f = 9
	elif practice:
		f = clip_frame("idle", t * 1000.0)
	elif hit > 0.0:
		f = 6 if hit > 0.09 else 7
	elif warn < WARN:
		f = 4 if warn > 0.17 else 5
	elif enemy - player > 174.0:
		f = clip_frame("walk", t * 1000.0)
	else:
		f = clip_frame("idle", t * 1000.0)
	var dx := 0.0
	match f:
		6:
			dx = -51.0
		7:
			dx = -24.0
		5:
			dx = -15.0
	return [f, dx + recoil * 115.0, -recoil * 95.0]


## Dáng của Dế Mèn khi không tung chiêu: [bảng ("punch_right", ...), khung].
func hero_pose(held: Dictionary) -> Array:
	if strike > 0.0:
		return ["%s_right" % atk, mini(5, int(floor((PUNCH_T - strike) * 13.0)))]
	if guarding(held):
		return ["sit_right", 4]
	if moving != 0:
		return ["walk_right", int(floor(t * 10.0)) % 6]
	return ["punch_right", 0]


## Dáng của Dế Mèn khi đang tung chiêu: [bảng, khung, độ nhảy lên (px)].
func skill_pose() -> Array:
	var d: Dictionary = SKILLS[sp]
	var u := _clamp(age / float(d["total"]), 0.0, 0.99999)
	var poses := String(d["poses"]).split(" ")
	var tok: String = poses[mini(int(floor(u * float(poses.size()))), poses.size() - 1)]
	var sheet: String = {"p": "punch", "k": "kick", "j": "jump", "s": "sit", "w": "walk"}[tok[0]]
	var lift := 0.0
	if sp == 1:
		lift = maxf(0.0, 1.0 - pow((u - 0.506) / 0.30, 2.0)) * 95.0
	elif sp == 2:
		lift = maxf(0.0, 1.0 - pow((u - 0.477) / 0.253, 2.0)) * 104.0
	return ["%s_right" % sheet, int(tok.substr(1)), lift]


func difficulty() -> String:
	var r := float(POWER[sel]) / float(my_power())
	if r > 1.55:
		return "duel_vhard"
	if r > 1.15:
		return "duel_hard"
	if r < 0.9:
		return "duel_easy"
	return "duel_fair"
