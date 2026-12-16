class_name RunSim
extends RefCounted
## Lõi mô phỏng một lượt chạy. Không đụng đến đồ họa hay âm thanh nên kiểm thử
## được không cần cửa sổ. Độ cao tính từ mặt đất lên (h dương = bay lên),
## x là tọa độ thế giới (cuộn sang trái khi Dế Mèn chạy).
##
## Luật chơi: Dế Mèn tự chạy, Chị Cốc đuổi sau lưng. Đụng vật cản thì mất
## khoảng cách với Chị Cốc; hết khoảng cách là thua. Hạt sương nhặt được và
## thời gian chạy yên ổn sẽ kéo khoảng cách ra xa lại.

enum Status { PLAYING, WON, LOST }

const GRAVITY := 2300.0
const JUMP_V := 800.0
const DJUMP_V := 700.0
## Giữ phím cúi khi đang rơi thì rơi nhanh hơn.
const FAST_FALL := 2.4
const PX_PER_M := 40.0
## Vị trí ngang của Dế Mèn trên màn hình.
const PLAYER_X := 220.0
const HALF_W := 14.0
const STAND_H := 50.0
const DUCK_H := 24.0
## Nhả nút nhảy sớm hơn mức này thì mới cắt cú nhảy (nhảy ngắn vẫn đủ qua đá).
const JUMP_CUT_AFTER := 0.09
const JUMP_BUFFER := 0.1
const SPAWN_AHEAD := 1500.0
## Đoạn cuối chương để trống, không đặt vật cản.
const FINISH_CLEAR := 500.0
const FIRST_OBSTACLE_X := 900.0
const GAP_START := 0.7
const GAP_HIT := 0.3
const GAP_REGEN := 0.02
const GAP_DEW := 0.03
const INVUL_TIME := 1.2
const STUMBLE_TIME := 0.5
const STUMBLE_SPEED := 0.55
const DEW_R := 14.0
## Đấm / đá: đòn kéo dài ATTACK_TIME giây, chỉ trúng trong khoảng [FROM, TO] ứng với khung ra đòn
## của hoạt ảnh. Tầm với tính từ mép trước thân. Trúng thì nghỉ ngắn, hụt thì hụt hơi lâu.
const ATTACK_TIME := 0.4
const ATTACK_FROM := 0.08
const ATTACK_TO := 0.24
const ATTACK_REACH := 70.0
const ATTACK_REST_HIT := 0.15
const ATTACK_REST_MISS := 0.7
## Đánh vỡ vật cản được cộng một chút khoảng cách với Chị Cốc.
const GAP_SMASH := 0.04

var chapter: Dictionary
var chapter_index := 0
var goal_m := 0.0
var speed0 := 0.0
var speed1 := 0.0
var rng := RandomNumberGenerator.new()
var status := Status.PLAYING
var time := 0.0
## Quãng đường đã cuộn, tính bằng pixel.
var scroll := 0.0
var h := 0.0
var vy := 0.0
var jumps_left := 2
var crouch := false
var airborne := false
var gap := GAP_START
var hits := 0
var dew := 0
var dew_total := 0
var invul := 0.0
var stumble := 0.0
## Thời gian kể từ lúc ra đòn (âm là không đang đánh), kiểu đòn ("punch" hoặc "kick"),
## số vật cản đã đánh vỡ và nơi vỡ gần nhất (x thế giới, độ cao) để làm hiệu ứng.
var attack_t := -1.0
var attack_kind := ""
var attack_hit := false
var smashed := 0
var last_smash := Vector2.ZERO
## Thời gian nghỉ còn lại trước khi ra đòn tiếp; max là ATTACK_REST_MISS.
var attack_rest := 0.0
## Mỗi phần tử: {kind, x, w, y0, y1, hit}.
var obstacles: Array[Dictionary] = []
## Mỗi phần tử: {x, h, taken}.
var pickups: Array[Dictionary] = []
## Sự kiện của bước vừa chạy (cho âm thanh, hiệu ứng): jump, djump, land, dew, hit, swing, smash, won, lost.
var events: Array[String] = []

var _next_x := FIRST_OBSTACLE_X
var _spawn_done := false
var _jump_time := 0.0
var _jump_cut := true
var _jump_buffer := 0.0


func _init(index: int = 0, seed_value: int = 1) -> void:
	chapter_index = index
	chapter = Chapters.LIST[index]
	goal_m = float(chapter["goal"])
	speed0 = float(chapter["speed0"])
	speed1 = float(chapter["speed1"])
	rng.seed = seed_value
	_spawn_until(SPAWN_AHEAD)


## Hộp va chạm của từng kiểu vật cản: bề rộng và khoảng độ cao [y0, y1].
static func box_of(kind: int) -> Dictionary:
	match kind:
		Chapters.Kind.ROCK:
			return {"w": 48.0, "y0": 0.0, "y1": 44.0}
		Chapters.Kind.THORN:
			return {"w": 70.0, "y0": 0.0, "y1": 34.0}
		Chapters.Kind.PUDDLE:
			## Chỉ vướng khi chân còn sát đất.
			return {"w": 120.0, "y0": -100.0, "y1": 6.0}
		Chapters.Kind.DRAGONFLY:
			return {"w": 60.0, "y0": 40.0, "y1": 84.0}
		_:
			## Mạng nhện: chặn từ độ cao 36 lên trần, phải cúi để chui.
			return {"w": 30.0, "y0": 36.0, "y1": 2000.0}


func distance_m() -> float:
	return scroll / PX_PER_M


func speed_at(dist_m: float) -> float:
	if goal_m > 0.0:
		return lerpf(speed0, speed1, clampf(dist_m / goal_m, 0.0, 1.0))
	return minf(speed0 + dist_m * 0.12, speed1)


func current_speed() -> float:
	var s := speed_at(distance_m())
	if stumble > 0.0:
		s *= STUMBLE_SPEED
	return s


## Vạch đích (tọa độ thế giới); chỉ có ý nghĩa khi chương có đích.
func finish_x() -> float:
	return goal_m * PX_PER_M + PLAYER_X


func stars() -> int:
	if status != Status.WON:
		return 0
	var n := 1
	if hits <= 1:
		n += 1
	if dew_total > 0 and float(dew) >= 0.6 * float(dew_total):
		n += 1
	return n


func step(dt: float, jump_pressed: bool, jump_held: bool, duck_held: bool, attack_pressed: bool = false) -> void:
	events.clear()
	if status != Status.PLAYING:
		return
	time += dt
	invul = maxf(0.0, invul - dt)
	var speed := speed_at(distance_m())
	if stumble > 0.0:
		stumble -= dt
		speed *= STUMBLE_SPEED
	scroll += speed * dt
	_spawn_until(scroll + SPAWN_AHEAD)
	gap = minf(1.0, gap + GAP_REGEN * dt)

	# Chuyển động đứng: nhảy, nhảy đôi, rơi.
	var on_ground := h <= 0.0 and vy <= 0.0
	if jump_pressed:
		_jump_buffer = JUMP_BUFFER
	_jump_buffer = maxf(0.0, _jump_buffer - dt)
	if _jump_buffer > 0.0 and jumps_left > 0:
		vy = JUMP_V if on_ground else DJUMP_V
		events.append("jump" if on_ground else "djump")
		jumps_left -= 1
		_jump_time = 0.0
		_jump_cut = false
		_jump_buffer = 0.0
		on_ground = false
	if not on_ground:
		var g := GRAVITY
		if duck_held and vy <= 0.0:
			g *= FAST_FALL
		vy -= g * dt
		h += vy * dt
		_jump_time += dt
		if not jump_held and vy > 0.0 and not _jump_cut and _jump_time > JUMP_CUT_AFTER:
			vy *= 0.5
			_jump_cut = true
		if h <= 0.0:
			h = 0.0
			vy = 0.0
			jumps_left = 2
			events.append("land")
	airborne = h > 0.0
	crouch = duck_held and not airborne

	_step_attack(dt, attack_pressed)

	# Va chạm.
	var px0 := scroll + PLAYER_X - HALF_W
	var px1 := scroll + PLAYER_X + HALF_W
	var py0 := h
	var py1 := h + (DUCK_H if crouch else STAND_H)
	for o in obstacles:
		if o["hit"]:
			continue
		var ox: float = o["x"]
		if px1 <= ox or px0 >= ox + float(o["w"]):
			continue
		if py1 <= float(o["y0"]) or py0 >= float(o["y1"]):
			continue
		o["hit"] = true
		if invul <= 0.0:
			_hit()
			if status == Status.LOST:
				return
	for p in pickups:
		if p["taken"]:
			continue
		if absf(float(p["x"]) - (scroll + PLAYER_X)) > HALF_W + DEW_R:
			continue
		var ph: float = p["h"]
		if ph + DEW_R > py0 and ph - DEW_R < py1:
			p["taken"] = true
			dew += 1
			gap = minf(1.0, gap + GAP_DEW)
			events.append("dew")

	if goal_m > 0.0 and distance_m() >= goal_m:
		status = Status.WON
		events.append("won")
	_cleanup()


func attacking() -> bool:
	return attack_t >= 0.0


## Vật cản đánh vỡ được: mọi thứ trừ vũng nước.
static func breakable(kind: int) -> bool:
	return kind != Chapters.Kind.PUDDLE


func _step_attack(dt: float, pressed: bool) -> void:
	attack_rest = maxf(0.0, attack_rest - dt)
	if attack_t < 0.0:
		if pressed and attack_rest <= 0.0:
			attack_t = 0.0
			attack_hit = false
			attack_kind = _pick_attack_kind()
			events.append("swing")
		else:
			return
	else:
		attack_t += dt
	if attack_t >= ATTACK_FROM and attack_t <= ATTACK_TO:
		var front := scroll + PLAYER_X + HALF_W
		var y0 := h
		var y1 := h + STAND_H
		for o in obstacles:
			if o["hit"] or not breakable(int(o["kind"])):
				continue
			var ox: float = o["x"]
			if ox > front + ATTACK_REACH or ox + float(o["w"]) < scroll + PLAYER_X - HALF_W:
				continue
			if y1 <= float(o["y0"]) or y0 >= float(o["y1"]):
				continue
			o["hit"] = true
			o["smashed"] = true
			smashed += 1
			attack_hit = true
			gap = minf(1.0, gap + GAP_SMASH)
			last_smash = Vector2(maxf(ox, front), clampf(y0 + STAND_H * 0.5, float(o["y0"]), float(o["y1"])))
			events.append("smash")
	if attack_t >= ATTACK_TIME:
		attack_t = -1.0
		attack_rest = ATTACK_REST_HIT if attack_hit else ATTACK_REST_MISS


## Đá khi trước mặt là vật cản thấp trên mặt đất (đá, gai); đấm với chuồn chuồn và mạng nhện;
## không có gì trước mặt thì đá khi đang bay, đấm khi đang đứng.
func _pick_attack_kind() -> String:
	var front := scroll + PLAYER_X + HALF_W
	var look := ATTACK_REACH + current_speed() * ATTACK_TO
	var best := INF
	var kind := -1
	for o in obstacles:
		if o["hit"] or not breakable(int(o["kind"])):
			continue
		var ox: float = o["x"]
		if ox + float(o["w"]) < front - HALF_W * 2.0 or ox > front + look:
			continue
		if ox < best:
			best = ox
			kind = int(o["kind"])
	if kind == Chapters.Kind.ROCK or kind == Chapters.Kind.THORN:
		return "kick"
	if kind >= 0:
		return "punch"
	return "kick" if airborne else "punch"


func _hit() -> void:
	hits += 1
	gap -= GAP_HIT
	invul = INVUL_TIME
	stumble = STUMBLE_TIME
	events.append("hit")
	if gap <= 0.0:
		gap = 0.0
		status = Status.LOST
		events.append("lost")


func _cleanup() -> void:
	var limit := scroll - 300.0
	while not obstacles.is_empty() and float(obstacles[0]["x"]) + float(obstacles[0]["w"]) < limit:
		obstacles.pop_front()
	while not pickups.is_empty() and float(pickups[0]["x"]) < limit:
		pickups.pop_front()


func _pick_kind(dist_m: float) -> int:
	var table: Array = chapter["kinds"]
	var total := 0
	for e in table:
		total += int(e[1])
	var r := rng.randi_range(1, total)
	for e in table:
		r -= int(e[1])
		if r <= 0:
			return int(e[0])
	return int(table[0][0])


func _spawn_until(limit: float) -> void:
	while not _spawn_done and _next_x < limit:
		if goal_m > 0.0 and _next_x > goal_m * PX_PER_M - FINISH_CLEAR:
			_spawn_done = true
			break
		var kind := _pick_kind(_next_x / PX_PER_M)
		var b := box_of(kind)
		var w: float = b["w"]
		obstacles.append({"kind": kind, "x": _next_x, "w": w, "y0": b["y0"], "y1": b["y1"], "hit": false})
		_add_pickups(kind, _next_x, w)
		var wait := rng.randf_range(float(chapter["gap_min"]), float(chapter["gap_max"]))
		var spd := speed_at(_next_x / PX_PER_M)
		var open := spd * wait
		# Dải hạt sương trên đoạn trống giữa hai vật cản.
		if rng.randf() < 0.5:
			for i in 3:
				_add_dew(_next_x + w + open * 0.5 + (i - 1) * 40.0, 18.0)
		_next_x += w + open


func _add_pickups(kind: int, x: float, w: float) -> void:
	var cx := x + w * 0.5
	if kind == Chapters.Kind.ROCK or kind == Chapters.Kind.THORN or kind == Chapters.Kind.PUDDLE:
		# Vòng cung phía trên vật cản: nhảy qua là nhặt được.
		for i in 5:
			var u := (i - 2) / 2.0
			_add_dew(cx + u * 80.0, 70.0 + 45.0 * (1.0 - u * u))
	else:
		# Hàng thấp dưới chuồn chuồn và mạng nhện: cúi hoặc chạy bên dưới.
		for i in 5:
			_add_dew(cx - 80.0 + i * 40.0, 16.0)


func _add_dew(x: float, height: float) -> void:
	pickups.append({"x": x, "h": height, "taken": false})
	dew_total += 1
