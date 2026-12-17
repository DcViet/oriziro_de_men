class_name ChaseSim
extends RefCounted
## Đoạn đuổi bắt sau Chợ Lá: chạy trên đường Gốc Đa né quả gai và ong, vấp 3 lần thì Lão Chả gắp
## thả xuống Hang Rễ Đa và phải leo 12 bậc; thoát được thì mở chương II. Luật và số liệu chuyển từ
## kit của họa sĩ (Goc_Da_Parallax_Kit: flight.js). Thuần mô phỏng. Hệ 1280 x 720; độ cao tính
## hướng lên.
##
## Khác kit: thắng lần đầu được XP (bên ngoài trao), lượt "xem cảnh gắp" thì không; có nút "Về Gốc
## Đa".

## '1' là ong bay cao (phải cúi), '0' là quả gai (phải nhảy).
const PATTERN := "0100110101100101"
const FIRST := 1390.0
const SPACING := 720.0
const FINISH := FIRST + SPACING * 16.0
const HERO_X := 406.0
const MISSES := 3
const HIT_HALF := 54.0
const HIGH_CLEAR := 165.0
const LOW_CLEAR := 61.0
const RUN_JUMP := 908.0
const RUN_GRAVITY := 1940.0
## Bậc đá trong hang: bậc i ở độ cao i * RISE, tâm ngang STEPS[i].
const STEPS: Array[float] = [640.0, 853.0, 631.0, 412.0, 622.0, 840.0, 610.0, 397.0, 584.0, 804.0, 630.0, 425.0, 635.0]
const RISE := 141.0
const TOP := RISE * 12.0
const HALF_STEP := 104.0
const CLIMB_JUMP := 895.0
const CLIMB_GRAVITY := 1850.0
const CLIMB_SPEED := 392.0
## Cảnh gắp dài bấy nhiêu giây; tới GRAB_AT thì mỏ kẹp được khăn.
const SNATCH_TIME := 3.34
const GRAB_AT := 0.53
## Độ cao lúc Lão Chả nhả khăn trên miệng hang.
const DROP_HEIGHT := 252.0
const SUNRISE_TIME := 1.6
const TICK := 1.0 / 120.0

## "brief", "run", "snatch", "fall", "climb", "sunrise", "chapter".
var mode := "brief"
var paused := false
## Giây kể từ lúc vào chế độ hiện tại, và đồng hồ chung cho hoạt ảnh.
var time := 0.0
var t := 0.0
var x := HERO_X
var y := 0.0
var v := 0.0
var d := 0.0
var miss := 0
var flash := 0.0
var passed: Array[bool] = []
var level := 0
var highest := 0
var checkpoint := 0
var ground := true
var face := 1
var duck := false
var moving := false
## Vào từ nút "xem cảnh gắp" ở màn mở đầu: tới đỉnh không tính thưởng.
var practice := false
## Vừa vượt qua lần đầu (bên ngoài điền) để màn chương ghi XP thưởng.
var first_win := false
## click, jump, land, stumble, snatch, grab, fall, checkpoint, respawn, won, leave.
var events: Array[String] = []


func open() -> void:
	_reset()
	mode = "brief"


func _reset() -> void:
	paused = false
	time = 0.0
	x = HERO_X
	y = 0.0
	v = 0.0
	d = 0.0
	miss = 0
	flash = 0.0
	level = 0
	highest = 0
	checkpoint = 0
	ground = true
	face = 1
	duck = false
	moving = false
	practice = false
	first_win = false
	passed.resize(PATTERN.length())
	passed.fill(false)


static func obstacle_x(i: int) -> float:
	return FIRST + SPACING * i


static func is_high(i: int) -> bool:
	return PATTERN[i] == "1"


## Vật cản gần nhất còn ở phía trước Dế Mèn; -1 nếu đã hết.
func next_obstacle() -> int:
	for i in PATTERN.length():
		if not passed[i] and obstacle_x(i) - d > HERO_X - HIT_HALF:
			return i
	return -1


func playing() -> bool:
	return mode == "run" or mode == "climb"


## Nút và phím: run, watch (ở màn mở đầu), jump, pause, resume, again, leave.
func press(k: String) -> void:
	match k:
		"run":
			if mode == "brief":
				_reset()
				_change("run")
				events.append("click")
		"watch":
			if mode == "brief":
				_reset()
				practice = true
				miss = MISSES
				d = 2370.0
				_change("snatch")
				events.append("snatch")
		"jump":
			if playing() and ground and not paused:
				ground = false
				duck = false
				v = CLIMB_JUMP if mode == "climb" else RUN_JUMP
				events.append("jump")
		"pause":
			if playing() and not paused:
				paused = true
				events.append("click")
		"resume":
			if paused:
				paused = false
				events.append("click")
		"again":
			if mode == "chapter":
				open()
				events.append("click")
		"leave":
			events.append("leave")


func _change(to: String) -> void:
	mode = to
	time = 0.0


func _drop() -> void:
	_change("fall")
	x = STEPS[0]
	y = DROP_HEIGHT
	v = 0.0
	ground = false
	duck = false
	events.append("fall")


## Một bước mô phỏng. held: down (giữ cúi), left, right (đi trong hang).
func step(dt: float, held: Dictionary) -> void:
	events.clear()
	if paused:
		return
	while dt > 0.0:
		var h := minf(dt, TICK)
		_tick(h, held)
		dt -= h


func _tick(dt: float, held: Dictionary) -> void:
	t += dt
	time += dt
	match mode:
		"run":
			_run(dt, held)
		"snatch":
			if time >= GRAB_AT and time - dt < GRAB_AT:
				events.append("grab")
			if time > SNATCH_TIME:
				_drop()
		"fall":
			v -= 1190.0 * dt
			y += v * dt
			if y <= 0.0:
				y = 0.0
				v = 0.0
				ground = true
				_change("climb")
				events.append("land")
		"climb":
			_climb(dt, held)
		"sunrise":
			if time > SUNRISE_TIME:
				_change("chapter")


func _run(dt: float, held: Dictionary) -> void:
	d += dt * (390.0 + 183.0 * d / FINISH)
	duck = ground and bool(held.get("down", false))
	if not ground:
		v -= RUN_GRAVITY * dt
		y += v * dt
		if y <= 0.0:
			y = 0.0
			v = 0.0
			ground = true
			events.append("land")
	flash = maxf(0.0, flash - dt)
	for i in PATTERN.length():
		if passed[i] or absf(obstacle_x(i) - d - HERO_X) > HIT_HALF:
			continue
		var hit := (not duck and y < HIGH_CLEAR) if is_high(i) else y < LOW_CLEAR
		if not hit:
			continue
		passed[i] = true
		flash = 0.42
		miss += 1
		events.append("stumble")
		if miss >= MISSES:
			_change("snatch")
			events.append("snatch")
			return
	if d >= FINISH:
		_finish()


func _climb(dt: float, held: Dictionary) -> void:
	var dir := int(bool(held.get("right", false))) - int(bool(held.get("left", false)))
	moving = dir != 0
	if moving:
		face = dir
	x = clampf(x + dir * dt * CLIMB_SPEED, 246.0, 1034.0)
	# Bước hụt khỏi mép bậc thì rơi.
	if ground and absf(x - STEPS[level]) > HALF_STEP:
		ground = false
	if ground:
		return
	var old := y
	v -= CLIMB_GRAVITY * dt
	y += v * dt
	if v <= 0.0:
		for i in range(STEPS.size() - 1, -1, -1):
			var h := i * RISE
			if old >= h and y <= h and absf(x - STEPS[i]) <= HALF_STEP:
				level = i
				highest = maxi(highest, i)
				y = h
				v = 0.0
				ground = true
				events.append("land")
				if i % 4 == 0 and i > checkpoint:
					checkpoint = i
					events.append("checkpoint")
				if i == STEPS.size() - 1:
					_finish()
				return
	# Rơi quá sâu (hơn ba bậc, hay dưới mốc lưu) thì về mốc.
	if y < maxf(-128.0, maxf(checkpoint * RISE - 105.0, (highest - 3) * RISE - 125.0)):
		level = checkpoint
		highest = level
		x = STEPS[level]
		y = level * RISE
		v = 0.0
		ground = true
		events.append("respawn")


func _finish() -> void:
	_change("sunrise")
	duck = false
	events.append("won")
