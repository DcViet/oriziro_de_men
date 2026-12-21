class_name ChaseSim
extends RefCounted
## Đoạn đuổi bắt sau Chợ Lá: chạy trên đường Gốc Đa né quả gai và ong, vấp 3 lần thì Lão Chả gắp
## thả xuống Hang Rễ Đa và phải leo 12 bậc; thoát được thì mở chương II. Luật và số liệu chuyển từ
## kit của họa sĩ (Goc_Da_Parallax_Kit: flight.js). Thuần mô phỏng. Hệ 1280 x 720; độ cao tính
## hướng lên.
##
## Khác kit: thắng lần đầu được XP (bên ngoài trao), lượt "xem cảnh gắp" thì không; có nút "Về Gốc
## Đa". Đoạn leo hang khó hơn kit theo yêu cầu: có bậc trượt qua lại, bậc đứng lên thì sụp rồi lát
## sau mới hiện lại, và Lão Chả đi đi về về. Chỉ được nhảy lúc Lão đi vắng: Lão ở nhà mà Dế Mèn đang
## trên không thì bị tóm, ném xuống mốc lưu; đứng yên trên bậc thì Lão không thấy.

## '1' là ong bay cao (phải cúi), '0' là quả gai (phải nhảy).
const PATTERN := "0100110101100101"
const FIRST := 1390.0
const SPACING := 720.0
const FINISH := FIRST + SPACING * 16.0
const HERO_X := 406.0
const MISSES := 3
const HIT_HALF := 54.0
## Dế Mèn vẽ cùng cỡ chuẩn ở mọi màn 2D (ô 512 vẽ 0,45; bản đầu của màn rượt vẽ 0,375), nên mọi số đo theo chiều cao nhân RUN_K = 0,45 / 0,375;
## nhảy thì nhân cả vận tốc lẫn trọng lực, thời gian bay giữ nguyên (độ khó không đổi).
const RUN_K := 0.45 / 0.375
const HIGH_CLEAR := 165.0 * RUN_K
const LOW_CLEAR := 61.0 * RUN_K
const RUN_JUMP := 908.0 * RUN_K
const RUN_GRAVITY := 1940.0 * RUN_K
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
## Bậc i trượt qua lại quanh STEPS[i] biên độ SLIDE[i] (0 là đứng yên), mỗi vòng PERIOD[i] giây.
const SLIDE: Array[float] = [0.0, 0.0, 70.0, 0.0, 0.0, 95.0, 0.0, 90.0, 0.0, 0.0, 100.0, 60.0, 0.0]
const PERIOD: Array[float] = [1.0, 1.0, 3.6, 1.0, 1.0, 3.0, 1.0, 2.8, 1.0, 1.0, 2.6, 3.2, 1.0]
## Bậc sụp: đứng lên thì còn CRUMBLE_HOLD giây, biến mất CRUMBLE_GONE giây rồi hiện lại.
const CRUMBLY: Array[int] = [3, 6, 9, 11]
const CRUMBLE_HOLD := 2.0
const CRUMBLE_GONE := 3.5
## Lão Chả đi vắng (lần lượt theo danh sách), báo sắp về BIRD_WARN giây, rồi ở nhà.
const BIRD_AWAY: Array[float] = [6.0, 4.6, 5.4, 4.2, 5.0]
const BIRD_HOME: Array[float] = [2.6, 3.0, 2.4, 2.8]
const BIRD_WARN := 1.3
## Cảnh bị ném: tới THROW_GRAB thì mỏ kẹp khăn, tới THROW_TIME thì nhả trên mốc lưu.
const THROW_GRAB := 0.45
const THROW_TIME := 1.35
## Đoạn mở đầu: Dế Mèn đứng yên một chỗ trên màn hình (như màn chạy) còn nền trượt khi đi. Người ở chợ nói vọng theo (mỗi câu WARN_LINE giây, câu đầu
## sau WARN_START giây), rồi Lão Chả mới xuất hiện và bay vòng CIRCLE_TIME giây; thấy Dế Mèn thì ALERT_TIME giây sững lại, rồi bay tới SWOOP_TIME giây và cuộc chạy bắt đầu.
const WARN_LINE := 2.4
const WARN_START := 0.5
const CIRCLE_TIME := 3.6
const ALERT_TIME := 1.1
const SWOOP_TIME := 1.3
## Hết chặng (đạt 100%) Dế Mèn tự cúi chạy vào vòm lúa tiền cảnh, Lão Chả không theo được: nền chạy tiếp tới ESC_STOP giây (cuộn ESC_SCROLL điểm), vòm lúa trượt vào từ mép phải;
## Mèn cúi từ ESC_DUCK, chạy vào vòm lúa (tới x = ESC_HOLE_STOP) trong khoảng ESC_STOP tới ESC_IN; từ ESC_BIRD Lão Chả bay lên lượn vòng trên vòm lúa (tâm ESC_BIRD_X), từ ESC_TALK nói lần lượt
## ESC_LINES (mỗi câu ESC_LINE giây), tới ESC_LEAVE thì bay đi; hết ESCAPE_TIME thì sang cánh đồng.
const ESC_STOP := 1.3
const ESC_SCROLL := 740.0
const ESC_HOLE_STOP := 1185.0
const ESC_BIRD_X := 880.0
const ESC_DUCK := 0.8
const ESC_IN := 2.5
const ESC_BIRD := 2.0
const ESC_TALK := 2.8
const ESC_LINE := 2.2
const ESC_LINES := [["chase_n_bird", "ch_esc1"], ["chase_n_bird", "ch_esc2"]]
const ESC_LEAVE := ESC_TALK + 2.0 * ESC_LINE   # (mỗi câu người chơi bấm tiếp; mốc này là lúc Lão bay đi khi đã đọc xong)
const ESCAPE_TIME := ESC_LEAVE + 0.9


## Câu Lão Chả đang nói lúc lượn trên vòm lúa: [khoá tên, khoá lời]; rỗng khi chưa tới hay đã hết.
func esc_line() -> Array:
	return ESC_LINES[esc_i] if esc_wait() else []


## Lời thoại do người chơi bấm tiếp hay bỏ qua (không tự chạy): lời người ở chợ lúc dạo (warn) và lời Lão Chả lúc trốn (ESC_LINES).
## Chờ thì đồng hồ `time` đứng lại; đọc xong mới chạy tiếp.
var warn_i := 0
var esc_i := 0
## Giây từ lúc câu hiện (bấm sớm hơn TAP_WAIT thì chưa ăn, khỏi lỡ tay).
var line_age := 0.0
## Góc lượn của Lão Chả quanh vòm lúa (đếm giây, dừng khi Lão bay đi).
var orbit_t := 0.0
const TAP_WAIT := 0.3


func warn_wait() -> bool:
	return mode == "free" and warn_i < warn.size()


func esc_wait() -> bool:
	return mode == "escape" and time >= ESC_TALK and esc_i < ESC_LINES.size()


## Đang có câu thoại chờ người chơi bấm.
func line_wait() -> bool:
	return warn_wait() or esc_wait()


func _next_line() -> void:
	if line_age < TAP_WAIT:
		return
	line_age = 0.0
	events.append("click")
	if warn_wait():
		warn_i += 1
	elif esc_wait():
		esc_i += 1
		if esc_i >= ESC_LINES.size():
			time = ESC_LEAVE


func _skip_lines() -> void:
	if warn_wait():
		warn_i = warn.size()
		events.append("click")
	elif esc_wait():
		esc_i = ESC_LINES.size()
		time = ESC_LEAVE
		events.append("click")
## Cuộc chạy tăng tốc từ đứng yên lên hết tốc độ trong bấy nhiêu giây.
const RUN_RAMP := 0.9
const FREE_SPEED := 207.0
## Về đích (chạy xong hay leo hết hang) thì màn tối dần SUNRISE_TIME giây rồi sang cánh đồng.
const SUNRISE_TIME := 0.6
## Cánh đồng: chỗ Dế Mèn bắt đầu, chỗ tới cửa Gốc Đa (hệ thế giới) và tốc độ đi.
const FIELD_START := 200.0
const FIELD_END := 2800.0
const FIELD_SPEED := 252.0
## Bấm vào lối Gốc Đa thì màn tối dần trong bấy nhiêu giây rồi chuyển sang trận thủ thành.
const FIELD_LEAVE := 1.2
const TICK := 1.0 / 120.0

## "free", "alert", "swoop", "run", "escape" (hết chặng: chui vào vòm lúa), "snatch", "fall", "climb", "thrown", "sunrise" (nhịp ngắn sau khi leo hết hang), "field".
var mode := "free"
## Về đích từ trong hang (để màn tối dần vẽ đúng cảnh).
var from_cave := false
var paused := false
## Giây kể từ lúc vào chế độ hiện tại, và đồng hồ chung cho hoạt ảnh.
var time := 0.0
var t := 0.0
var x := HERO_X
## Quãng đường chân đã bước (luôn tăng, cả khi đi lùi): nhịp chân tính theo đây, không theo x, nên đi trái chân không chạy ngược.
var odo := 0.0
## Quãng nền đã trượt lúc dạo tự do (đoạn chạy nối tiếp từ đây nên nền không nhảy).
var base := 0.0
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
## Lão Chả lúc đang leo: "away", "warn", "home"; bird_left là giây còn lại của quãng đó.
var bird := "away"
var bird_left := 0.0
var bird_round := 0
## Lúc Dế Mèn đứng lên từng bậc sụp (theo đồng hồ t); -1 là còn nguyên.
var crumbled: Array[float] = []
## Chỗ bị tóm, để cảnh ném kéo Dế Mèn từ đó về mốc lưu.
var thrown_from := Vector2.ZERO
var duck := false
## Cúi liên tục bao lâu, và đã thả cúi bao lâu (giây; để vẽ hạ người, đứng lên).
var duck_t := 0.0
var rise_t := 9.0
var moving := false
## Vào từ nút "xem cảnh gắp" ở màn mở đầu: tới đỉnh không tính thưởng.
var practice := false
## Vừa vượt qua lần đầu (bên ngoài điền) để màn chương ghi XP thưởng.
var first_win := false
## Đã giữ được Gốc Đa (bên ngoài điền): bảng hướng dẫn có nút xem lại đoạn kết.
var replay := false
## Đã bấm vào lối Gốc Đa bao lâu (0 là chưa vào: Dế Mèn cứ đứng ở cánh đồng được).
var field_done := 0.0
## Đã nghe Dế đồng báo tin một lần (lần sau cậu chỉ hỏi lại); đã tới chỗ Dế đồng một lần chưa.
var news := false
var _reached := false
var _entered := false
## click, jump, land, stumble, snatch, grab, fall, checkpoint, respawn, crumble, break, bird_warn,
## bird_home, bird_gone, caught, won, arrive, siege, leave.
var events: Array[String] = []


## `warn_scene`: đoạn lời (StorySim) mà người ở chợ nói vọng theo lúc Dế Mèn bước đi (rỗng thì không có lời).
func open(warn_scene: String = "") -> void:
	_reset()
	mode = "free"
	warn = []
	if warn_scene != "" and StorySim.SCENES.has(warn_scene):
		warn = (StorySim.SCENES[warn_scene]["lines"] as Array).duplicate()


## Lời cảnh báo: [khoá tên người nói, khoá lời] từng câu.
var warn: Array = []


## Giây (từ lúc mở) Lão Chả bắt đầu xuất hiện, và giây Lão thấy Dế Mèn (hết đoạn dạo).
func bird_in() -> float:
	return 1.2


func free_time() -> float:
	return bird_in() + CIRCLE_TIME


## Câu đang nói lúc dạo: [khoá tên người nói, khoá lời]; rỗng khi chưa tới lượt hay đã hết.
func warn_line() -> Array:
	return warn[warn_i] if warn_wait() else []


func _reset() -> void:
	paused = false
	time = 0.0
	warn_i = 0
	esc_i = 0
	line_age = 0.0
	orbit_t = 0.0
	x = HERO_X
	base = 0.0
	y = 0.0
	v = 0.0
	d = 0.0
	from_cave = false
	miss = 0
	flash = 0.0
	level = 0
	highest = 0
	checkpoint = 0
	ground = true
	face = 1
	duck = false
	duck_t = 0.0
	rise_t = 9.0
	moving = false
	practice = false
	first_win = false
	passed.resize(PATTERN.length())
	passed.fill(false)
	crumbled.resize(STEPS.size())
	crumbled.fill(-1.0)
	bird_round = 0
	_bird_away()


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


## Tâm ngang của bậc i vào lúc `at`.
func ledge_x(i: int, at: float = t) -> float:
	return STEPS[i] + SLIDE[i] * sin(TAU * at / PERIOD[i] + i)


## Bậc còn đứng được không (bậc sụp đã biến mất thì không).
func solid(i: int) -> bool:
	return crumbled[i] < 0.0 or t - crumbled[i] < CRUMBLE_HOLD


## Còn bao nhiêu giây nữa Lão Chả về tới nhà; 0 nếu đang ở nhà.
func time_to_home() -> float:
	match bird:
		"away":
			return bird_left + BIRD_WARN
		"warn":
			return bird_left
	return 0.0


func _bird_away() -> void:
	bird = "away"
	bird_left = BIRD_AWAY[bird_round % BIRD_AWAY.size()]


## Đã đi tới cửa Gốc Đa.
func arrived() -> bool:
	return mode == "field" and x >= FIELD_END


func playing() -> bool:
	return mode == "free" or mode == "run" or mode == "climb" or mode == "field"


## Còn ở đoạn mở đầu (dạo, nhấp nháy, Lão bay tới), chưa chạy.
func prelude() -> bool:
	return mode == "free" or mode == "alert" or mode == "swoop"


## Nút và phím: jump, pause, resume, leave (trong bảng tạm dừng), enter (lối Gốc Đa ở cuối cánh đồng), ending (xem lại đoạn kết, cũng ở bảng tạm dừng).
## run và watch là lối tắt cho kiểm thử: bỏ qua đoạn mở đầu, vào thẳng cuộc chạy hay cảnh gắp.
func press(k: String) -> void:
	match k:
		"run":
			if prelude():
				_reset()
				_change("run")
				x = HERO_X
				events.append("click")
		"watch":
			if prelude():
				_reset()
				practice = true
				miss = MISSES
				d = 2370.0
				_change("snatch")
				events.append("snatch")
		"jump":
			if (mode == "run" or mode == "climb") and ground and not paused:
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
		"talk":
			# Chạm Dế đồng (hay bấm E) khi đã tới gần: main mở cuộc trò chuyện có lựa chọn.
			if mode == "field" and field_done == 0.0 and x >= FIELD_END - 60.0:
				events.append("talk")
		"enter":
			# Chọn "Chiến" với Dế đồng: màn tối dần rồi vào trận thủ thành.
			if mode == "field" and field_done == 0.0:
				field_done = 0.001
		"ending":
			if paused and replay:
				events.append("ending")
		"next":
			_next_line()
		"skip":
			_skip_lines()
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
	line_age += dt
	match mode:
		"free":
			# Còn lời chờ bấm thì giờ đứng lại (Lão Chả chưa tới).
			if warn_wait():
				time = 0.0
			_walk_free(dt, held)
			if time >= free_time():
				_change("alert")
				events.append("bird_warn")
		"alert":
			_walk_free(dt, held)
			if time >= ALERT_TIME:
				_change("swoop")
				events.append("bird_home")
		"swoop":
			# Dế Mèn bước tới chỗ chạy (nếu đang đứng phía sau) trong lúc Lão Chả bay tới.
			var x0 := x
			x = move_toward(x, HERO_X, 420.0 * dt)
			moving = absf(x - x0) > 0.01
			face = 1 if HERO_X >= x0 else -1
			odo += absf(x - x0)
			if time >= SWOOP_TIME:
				x = HERO_X
				moving = false
				face = 1
				_change("run")
				events.append("click")
				events.append("run_start")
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
				level = 0
				_change("climb")
				bird_round = 0
				_bird_away()
				events.append("land")
		"climb":
			_climb(dt, held)
		"thrown":
			_thrown(dt)
		"field":
			_field(dt, held)
		"sunrise":
			if time > SUNRISE_TIME:
				_to_field()
		"escape":
			# Nền chạy tiếp một quãng rồi dừng, sau đó Mèn tự chạy vào vòm lúa.
			if time < ESC_STOP:
				d += ESC_SCROLL / ESC_STOP * dt
			if time < ESC_LEAVE:
				orbit_t += dt
			if time < ESC_TALK:
				line_age = 0.0
			elif esc_i < ESC_LINES.size():
				time = ESC_TALK
			if time > ESCAPE_TIME:
				_to_field()


func _to_field() -> void:
	x = FIELD_START
	field_done = 0.0
	news = false
	_reached = false
	_entered = false
	face = 1
	moving = false
	ground = true
	_change("field")


## Dạo tự do trên màn hình trước khi Lão Chả tới.
func _walk_free(dt: float, held: Dictionary) -> void:
	var dir := int(bool(held.get("right", false))) - int(bool(held.get("left", false)))
	moving = dir != 0
	if moving:
		face = dir
	# Dế Mèn đứng yên một chỗ, nền trượt theo bước chân.
	base = maxf(-300.0, base + dir * dt * FREE_SPEED)
	odo += absf(dir) * dt * FREE_SPEED


func _run(dt: float, held: Dictionary) -> void:
	# Lúc mới vào chạy nền và chân tăng tốc dần từ đứng yên (không giật từ 0 lên hết tốc độ, đỡ trượt hình).
	d += dt * (390.0 + 183.0 * d / FINISH) * smoothstep(0.0, 1.0, time / RUN_RAMP)
	var was_duck := duck
	duck = ground and bool(held.get("down", false))
	if duck:
		duck_t += dt
	else:
		duck_t = 0.0
		rise_t = 0.0 if was_duck else rise_t + dt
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


func _bird_tick(dt: float) -> void:
	bird_left -= dt
	if bird_left > 0.0:
		return
	match bird:
		"away":
			bird = "warn"
			bird_left = BIRD_WARN
			events.append("bird_warn")
		"warn":
			bird = "home"
			bird_left = BIRD_HOME[bird_round % BIRD_HOME.size()]
			events.append("bird_home")
		"home":
			bird_round += 1
			_bird_away()
			events.append("bird_gone")


func _crumble_tick(dt: float) -> void:
	for i in CRUMBLY:
		if crumbled[i] < 0.0:
			continue
		var age := t - crumbled[i]
		if age >= CRUMBLE_HOLD and age - dt < CRUMBLE_HOLD:
			events.append("break")
		if age >= CRUMBLE_HOLD + CRUMBLE_GONE:
			crumbled[i] = -1.0
	if ground and not solid(level):
		ground = false


## Đứng yên ở mốc lưu, mọi bậc sụp lành lại.
func _to_checkpoint() -> void:
	level = checkpoint
	highest = level
	x = STEPS[level]
	y = level * RISE
	v = 0.0
	ground = true
	crumbled.fill(-1.0)


func _climb(dt: float, held: Dictionary) -> void:
	_bird_tick(dt)
	_crumble_tick(dt)
	# Đứng trên bậc trượt thì trượt theo.
	if ground:
		x += ledge_x(level) - ledge_x(level, t - dt)
	var dir := int(bool(held.get("right", false))) - int(bool(held.get("left", false)))
	moving = dir != 0
	if moving:
		face = dir
	var x0 := x
	x = clampf(x + dir * dt * CLIMB_SPEED, 246.0, 1034.0)
	odo += absf(x - x0)
	# Bước hụt khỏi mép bậc thì rơi.
	if ground and absf(x - ledge_x(level)) > HALF_STEP:
		ground = false
	if ground:
		return
	# Lão đang ở nhà mà còn trên không thì bị tóm.
	if bird == "home":
		thrown_from = Vector2(x, y)
		ground = false
		_change("thrown")
		events.append("caught")
		return
	var old := y
	v -= CLIMB_GRAVITY * dt
	y += v * dt
	if v <= 0.0:
		for i in range(STEPS.size() - 1, -1, -1):
			var h := i * RISE
			if old >= h and y <= h and solid(i) and absf(x - ledge_x(i)) <= HALF_STEP:
				level = i
				highest = maxi(highest, i)
				y = h
				v = 0.0
				ground = true
				events.append("land")
				if CRUMBLY.has(i) and crumbled[i] < 0.0:
					crumbled[i] = t
					events.append("crumble")
				if i % 4 == 0 and i > checkpoint:
					checkpoint = i
					events.append("checkpoint")
				if i == STEPS.size() - 1:
					_finish()
				return
	# Rơi quá sâu (hơn ba bậc, hay dưới mốc lưu) thì về mốc.
	if y < maxf(-128.0, maxf(checkpoint * RISE - 105.0, (highest - 3) * RISE - 125.0)):
		_to_checkpoint()
		events.append("respawn")


## Lão Chả sà xuống kẹp khăn, tha về mốc lưu rồi nhả; xong Lão lại đi vắng.
func _thrown(dt: float) -> void:
	if time >= THROW_GRAB and time - dt < THROW_GRAB:
		events.append("grab")
	var k := clampf((time - THROW_GRAB) / (THROW_TIME - THROW_GRAB), 0.0, 1.0)
	k = k * k * (3.0 - 2.0 * k)
	var to := Vector2(STEPS[checkpoint], checkpoint * RISE + 150.0)
	var at := thrown_from.lerp(to, k)
	x = at.x
	y = at.y
	if time < THROW_TIME:
		return
	level = checkpoint
	highest = checkpoint
	v = 0.0
	ground = false
	crumbled.fill(-1.0)
	bird_round += 1
	_bird_away()
	_change("climb")
	events.append("respawn")


## Đi ngang cánh đồng bằng hai mũi tên. Tới chỗ Dế đồng thì báo tin (một lần), xong mới có lối vào Gốc Đa;
## vào lối đó thì màn tối dần rồi sang trận thủ thành, còn không thì Dế Mèn cứ đứng chơi ở cánh đồng.
func _field(dt: float, held: Dictionary) -> void:
	if field_done > 0.0:
		moving = false
		field_done += dt
		if field_done >= FIELD_LEAVE and not _entered:
			_entered = true
			events.append("siege")
		return
	var dir := int(bool(held.get("right", false))) - int(bool(held.get("left", false)))
	moving = dir != 0 and not (dir > 0 and x >= FIELD_END)
	if dir != 0:
		face = dir
	var x0 := x
	x = clampf(x + dir * dt * FIELD_SPEED, FIELD_START, FIELD_END)
	odo += absf(x - x0)
	if x >= FIELD_END and not _reached:
		_reached = true
		events.append("arrive")


func _finish() -> void:
	from_cave = mode == "climb"
	_change("sunrise" if from_cave else "escape")
	duck = false
	events.append("won")
